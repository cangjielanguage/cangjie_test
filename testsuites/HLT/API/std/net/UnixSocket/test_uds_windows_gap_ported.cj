/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args 

import std.net.*
import std.sync.*
import std.time.*
import std.unittest.*
import std.unittest.testmacro.*

func trunc(s: String, n: Int64): String {
    return if (s.size <= n) { s } else { s[0..n] }
}

@Test
public class Test_UdsWindowsGapPorted {

    @TestCase
    func case_uds_stream_echo(): Unit {
        let sockPath = "uds_hlt_r22_echo.sock"
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverTask = spawn {
            let server = UnixServerSocket(bindAt: sockPath)
            try {
                ready.dec()
                let conn = server.accept(timeout: Some(Duration.second * 3))
                let buf = Array<Byte>(256, repeat: 0u8)
                conn.readTimeout = Some(Duration.second * 3)
                let n = conn.read(buf)
                if (n > 0) {
                    conn.write(buf[0..n])
                }
                conn.close()
            } catch (e: Exception) {
                println("[uds-srv] ${trunc("${e}", 60)}")
            } finally {
                server.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        var connected = false
        var echoOk = false
        let client = UnixSocket(sockPath)
        try {
            client.connect(timeout: Some(Duration.second * 3))
            connected = true
            client.write([1u8, 2u8, 3u8])
            let rb = Array<Byte>(16, repeat: 0u8)
            client.readTimeout = Some(Duration.second * 3)
            let n = client.read(rb)
            echoOk = n == 3
        } catch (e: Exception) {
            println("[uds-cli] ${trunc(e.message, 60)}")
        }
        client.close()
        done.waitUntilZero()
        serverTask.get()
        @Expect(connected)
        @Expect(echoOk)
    }

    @TestCase
    func case_uds_datagram_loopback(): Unit {
        let rPath = "uds_hlt_r22_dg_r.sock"
        let cPath = "uds_hlt_r22_dg_c.sock"
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let gotN = AtomicInt64(-1)
        let serverTask = spawn {
            let u = UnixDatagramSocket(bindAt: rPath)
            try {
                ready.dec()
                u.bind()
                let buf = Array<Byte>(64, repeat: 0u8)
                u.receiveTimeout = Some(Duration.second * 3)
                let (_, n) = u.receiveFrom(buf)
                gotN.store(Int64(n))
            } catch (e: Exception) {
                println("[dgsrv] ${trunc("${e}", 60)}")
            } finally {
                u.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        var sent = false
        let u = UnixDatagramSocket(bindAt: cPath)
        try {
            u.bind()
            u.sendTo(UnixSocketAddress(rPath), [4u8, 5u8, 6u8])
            sent = true
        } catch (e: Exception) {
            println("[dgcli] ${trunc(e.message, 60)}")
        }
        u.close()
        done.waitUntilZero()
        serverTask.get()
        @Expect(sent)
        @Expect(gotN.load() == 3)
    }

    @TestCase
    func case_uds_paths_no_hang(): Unit {
        let sockPath = "uds_hlt_r22_nh.sock"
        let start = DateTime.now()
        var streamOk = false
        let client = UnixSocket(sockPath)
        try {
            client.connect(timeout: Some(Duration.second * 3))
            streamOk = true
        } catch (e: SocketException) {
            streamOk = false
        }
        client.close()
        @Expect(streamOk || DateTime.now() - start < Duration.second * 3)

        let start2 = DateTime.now()
        var dgOk = false
        let w = UnixDatagramSocket(bindAt: sockPath)
        try {
            w.bind()
            dgOk = true
        } catch (e: SocketException) {
            dgOk = false
        }
        w.close()
        @Expect(dgOk || DateTime.now() - start2 < Duration.second * 3)
    }
}
