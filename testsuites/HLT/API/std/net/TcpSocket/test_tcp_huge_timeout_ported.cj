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

func hugePort(sa: SocketAddress): UInt16 {
    return (sa as IPSocketAddress).getOrThrow().port
}

func hugeDuration(): Duration {
    return Duration.second * 100000000
}

@Test
public class Test_TcpHugeTimeoutPorted {

    @TestCase
    func case_huge_timeout_setter_roundtrip(): Unit {
        let c = TcpSocket("127.0.0.1", 1)
        let huge = hugeDuration()
        var readOk = false
        var writeOk = false
        try {
            c.readTimeout = Some(huge)
            readOk = c.readTimeout == Some(huge)
            c.writeTimeout = Some(huge)
            writeOk = c.writeTimeout == Some(huge)
        } catch (e: Exception) {
            println("[ht-set] threw: ${trunc(e.message, 60)}")
        }
        c.close()
        @Expect(readOk)
        @Expect(writeOk)
    }

    @TestCase
    func case_huge_accept_wakes_on_connect(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let accepted = AtomicBool(false)
        let serverTask = spawn {
            let server = TcpServerSocket(bindAt: 0)
            try {
                server.bind()
                portRef.store(Int64(hugePort(server.localAddress)))
                ready.dec()
                let conn = server.accept(timeout: Some(hugeDuration()))
                accepted.store(true)
                conn.close()
            } catch (e: Exception) {
                println("[ht-acc] ${trunc("${e}", 60)}")
            } finally {
                server.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        sleep(Duration.millisecond * 500)
        var connected = false
        let client = TcpSocket("127.0.0.1", UInt16(portRef.load()))
        try {
            client.connect(timeout: Some(Duration.second * 3))
            connected = true
        } catch (e: Exception) {
            println("[ht-cli] ${trunc(e.message, 50)}")
        }
        client.close()
        done.waitUntilZero()
        serverTask.get()
        @Expect(accepted.load())
        @Expect(connected)
    }

    @TestCase
    func case_huge_read_timeout_returns_data(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverTask = spawn {
            let server = TcpServerSocket(bindAt: 0)
            try {
                server.bind()
                portRef.store(Int64(hugePort(server.localAddress)))
                ready.dec()
                let conn = server.accept(timeout: Some(Duration.second * 5))
                sleep(Duration.millisecond * 200)
                conn.write([0x77u8])
                sleep(Duration.millisecond * 300)
                conn.close()
            } catch (e: Exception) {
                println("[ht-rd] ${trunc("${e}", 60)}")
            } finally {
                server.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        let client = TcpSocket("127.0.0.1", UInt16(portRef.load()))
        client.connect()
        client.readTimeout = Some(hugeDuration())
        var got = false
        try {
            let n = client.read(Array<Byte>(16, repeat: 0u8))
            got = n == 1
        } catch (e: Exception) {
            println("[ht-read] threw: ${trunc(e.message, 50)}")
        }
        client.close()
        done.waitUntilZero()
        serverTask.get()
        @Expect(got)
    }
}
