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

@Test
public class Test_TcpMappedPorted {

    @TestCase
    func case_mapped_connect_loopback(): Unit {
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
                let buf = Array<Byte>(16, repeat: 0u8)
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

        let client = TcpSocket("::ffff:127.0.0.1", port)
        var connected = false
        var echoOk = false
        try {
            client.connect(timeout: Some(Duration.second * 2))
            connected = true
            client.write([1u8, 2u8, 3u8])
            let rb = Array<Byte>(16, repeat: 0u8)
            client.readTimeout = Some(Duration.second * 2)
            let n = client.read(rb)
            echoOk = n == 3
        } catch (e: Exception) {
            println("[mapped-connect] threw: ${e.message}")
        }
        client.close()
        @Expect(connected)
        @Expect(echoOk)
        done.waitUntilZero()
        serverTask.get()
    }

    @TestCase
    func case_mapped_server_bind(): Unit {
        var ok = false
        try {
            let server = TcpServerSocket(bindAt: IPSocketAddress.parse("[::ffff:127.0.0.1]:0"))
            server.bind()
            ok = true
            server.close()
        } catch (e: Exception) {
            println("[mapped-bind] threw: ${e.message}")
        }
        @Expect(ok)
    }

    @TestCase
    func case_bracketed_host_connect(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverTask = spawn {
            let server = TcpServerSocket(bindAt: IPSocketAddress.parse("[::1]:0"))
            try {
                server.bind()
                portRef.store(Int64(saPort(server.localAddress)))
                ready.dec()
                let conn = server.accept(timeout: Some(Duration.second * 3))
                conn.close()
            } catch (e: Exception) {
                println("[server6] no client: ${e.message}")
            } finally {
                server.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        let port = UInt16(portRef.load())

        var connected = false
        try {
            let client = TcpSocket("[::1]", port)
            client.connect(timeout: Some(Duration.second * 2))
            connected = true
            client.close()
        } catch (e: Exception) {
            println("[bracketed-host] threw: ${e.message}")
        }
        @Expect(connected)
        done.waitUntilZero()
        serverTask.get()
    }

    @TestCase
    func case_bare_host_v6_control(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverTask = spawn {
            let server = TcpServerSocket(bindAt: IPSocketAddress.parse("[::1]:0"))
            try {
                server.bind()
                portRef.store(Int64(saPort(server.localAddress)))
                ready.dec()
                let conn = server.accept(timeout: Some(Duration.second * 3))
                conn.close()
            } catch (e: Exception) {
                println("[server6b] no client: ${e.message}")
            } finally {
                server.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        let port = UInt16(portRef.load())

        var connected = false
        let client = TcpSocket("::1", port)
        try {
            client.connect(timeout: Some(Duration.second * 2))
            connected = true
            client.close()
        } catch (e: Exception) {
            println("[bare-host] threw: ${e.message}")
        }
        @Expect(connected)
        done.waitUntilZero()
        serverTask.get()
    }

    @TestCase
    func case_parse_layer_mapped_control(): Unit {
        let a = (IPAddress.parse("::ffff:127.0.0.1") as IPv6Address).getOrThrow()
        @Expect(a.isIPv4Mapped())
        @Expect(IPSocketAddress.parse("[::ffff:127.0.0.1]:9")
            == IPSocketAddress(IPAddress.parse("::ffff:127.0.0.1"), 9))
        @Expect(IPSocketAddress.parse("[::1]:9")
            == IPSocketAddress(IPAddress.parse("::1"), 9))
    }
}
