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

func saPort(sa: SocketAddress): UInt16 {
    return (sa as IPSocketAddress).getOrThrow().port
}

@When[os == "Windows"]
@Test
public class Test_TcpZeroTimeoutPorted {

    @TestCase
    func case_connect_zero_refused_nonstalling(): Unit {
        let s = TcpServerSocket(bindAt: 0)
        s.bind()
        let port = saPort(s.localAddress)
        s.close()

        let client = TcpSocket("127.0.0.1", port)
        let start = DateTime.now()
        var threw = false
        try {
            client.connect(timeout: Some(Duration.Zero))
        } catch (e: Exception) {
            threw = true
        }
        let elapsed = DateTime.now() - start
        client.close()
        @Expect(threw)
        @Expect(elapsed < Duration.second)
    }

    @TestCase
    func case_connect_zero_live_connects(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverTask = spawn {
            let server = TcpServerSocket(bindAt: 0)
            try {
                server.bind()
                portRef.store(Int64(saPort(server.localAddress)))
                ready.dec()
                let conn = server.accept(timeout: Some(Duration.second * 3))
                let buf = Array<Byte>(8, repeat: 0u8)
                conn.readTimeout = Some(Duration.second * 2)
                let n = conn.read(buf)
                if (n > 0) {
                    conn.write(buf[0..n])
                }
                conn.close()
            } catch (e: Exception) {
                println("[server] no client: ${e.message}")
            } finally {
                server.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        let port = UInt16(portRef.load())

        let client = TcpSocket("127.0.0.1", port)
        let start = DateTime.now()
        var connected = false
        var echoOk = false
        try {
            client.connect(timeout: Some(Duration.Zero))
            connected = true
            client.write([7u8, 7u8])
            let rb = Array<Byte>(8, repeat: 0u8)
            client.readTimeout = Some(Duration.second * 2)
            let n = client.read(rb)
            echoOk = n == 2
        } catch (e: Exception) {
            println("[connect-zero-live] threw: ${e.message}")
        }
        let elapsed = DateTime.now() - start
        client.close()
        @Expect(connected)
        @Expect(echoOk)
        @Expect(elapsed < Duration.second)
        done.waitUntilZero()
        serverTask.get()
    }

    @TestCase
    func case_read_zero_with_pending_data(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverTask = spawn {
            let server = TcpServerSocket(bindAt: 0)
            try {
                server.bind()
                portRef.store(Int64(saPort(server.localAddress)))
                ready.dec()
                let conn = server.accept(timeout: Some(Duration.second * 3))
                conn.write([9u8, 9u8])
                sleep(Duration.millisecond * 300)
                conn.close()
            } catch (e: Exception) {
                println("[server-rd] no client: ${e.message}")
            } finally {
                server.close()
                done.dec()
            }
        }
        ready.waitUntilZero()

        let client = TcpSocket("127.0.0.1", UInt16(portRef.load()))
        client.connect()
        sleep(Duration.millisecond * 200) // let data arrive
        client.readTimeout = Some(Duration.Zero)
        let start = DateTime.now()
        var got = false
        try {
            let n = client.read(Array<Byte>(16, repeat: 0u8))
            got = n == 2
        } catch (e: Exception) {
            println("[read-zero] threw: ${e.message}")
        }
        let elapsed = DateTime.now() - start
        client.close()
        @Expect(got)
        @Expect(elapsed < Duration.second)
        done.waitUntilZero()
        serverTask.get()
    }
}
