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

func saPort(sa: SocketAddress): UInt16 {
    return (sa as IPSocketAddress).getOrThrow().port
}

@When[os == "Windows"]
@Test
public class Test_TcpReadTimeoutSemantics {

    @TestCase
    func case_timeout_data_preserved(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverTask = spawn {
            let server = TcpServerSocket(bindAt: 0)
            try {
                server.bind()
                portRef.store(Int64(saPort(server.localAddress)))
                ready.dec()
                let conn = server.accept(timeout: Some(Duration.second * 5))
                sleep(Duration.millisecond * 700) // AFTER client's 200ms timeout
                conn.write(Array<UInt8>(1000, repeat: 0x11))
                sleep(Duration.millisecond * 300)
                conn.close()
            } catch (e: Exception) {
                println("[case_timeout_data_preserved] server: ${trunc("${e}", 50)}")
            } finally {
                server.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        let client = TcpSocket("127.0.0.1", UInt16(portRef.load()))
        client.connect(timeout: Some(Duration.second * 3))
        client.readTimeout = Some(Duration.millisecond * 200)
        var timeoutFired = false
        try {
            let _ = client.read(Array<UInt8>(4096, repeat: 0))
        } catch (e: SocketTimeoutException) {
            timeoutFired = true
        }
        @Expect(timeoutFired)
        client.readTimeout = Some(Duration.second * 2)
        var recovered: Int64 = -1
        var recThrew = ""
        try {
            recovered = client.read(Array<UInt8>(4096, repeat: 0))
        } catch (e: Exception) {
            recThrew = trunc("${e}", 60)
        }
        @Expect(recThrew == "")
        @Expect(recovered == 1000)
        client.close()
        done.waitUntilZero()
        serverTask.get()
    }

    @TestCase
    func case_partial_read_immediate(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverTask = spawn {
            let server = TcpServerSocket(bindAt: 0)
            try {
                server.bind()
                portRef.store(Int64(saPort(server.localAddress)))
                ready.dec()
                let conn = server.accept(timeout: Some(Duration.second * 5))
                conn.write(Array<UInt8>(5000, repeat: 0x22))
                sleep(Duration.millisecond * 400)
                conn.close()
            } catch (e: Exception) {
                println("[case_partial_read_immediate] server: ${trunc("${e}", 50)}")
            } finally {
                server.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        let client = TcpSocket("127.0.0.1", UInt16(portRef.load()))
        client.connect(timeout: Some(Duration.second * 3))
        client.readTimeout = Some(Duration.second * 1)
        var n1: Int64 = -1
        try {
            n1 = client.read(Array<UInt8>(65536, repeat: 0))
        } catch (e: Exception) {
            println("[case_partial_read_immediate] read1: ${trunc("${e}", 50)}")
        }
        @Expect(n1 == 4096)
        var n2: Int64 = -1
        try {
            n2 = client.read(Array<UInt8>(65536, repeat: 0))
        } catch (e: Exception) {
            println("[case_partial_read_immediate] read2: ${trunc("${e}", 50)}")
        }
        @Expect(n1 + n2 == 5000)
        client.close()
        done.waitUntilZero()
        serverTask.get()
    }

    @TestCase
    func case_no_loss_through_timeouts(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverTask = spawn {
            let server = TcpServerSocket(bindAt: 0)
            try {
                server.bind()
                portRef.store(Int64(saPort(server.localAddress)))
                ready.dec()
                let conn = server.accept(timeout: Some(Duration.second * 5))
                let chunk = Array<UInt8>(10240, repeat: 0x33)
                for (i in 0..100) {
                    conn.write(chunk)
                    sleep(Duration.millisecond * 5)
                }
                sleep(Duration.millisecond * 300)
                conn.close()
            } catch (e: Exception) {
                println("[case_no_loss_through_timeouts] server: ${trunc("${e}", 50)}")
            } finally {
                server.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        let client = TcpSocket("127.0.0.1", UInt16(portRef.load()))
        client.connect(timeout: Some(Duration.second * 3))
        client.readTimeout = Some(Duration.millisecond * 100)
        var total: Int64 = 0
        try {
            let buf = Array<UInt8>(65536, repeat: 0)
            while (total < 1024000) {
                try {
                    let n = client.read(buf)
                    if (n <= 0) {
                        break
                    }
                    total += n
                } catch (e: SocketTimeoutException) {
                }
            }
        } catch (e: Exception) {
            println("[case_no_loss_through_timeouts] reader: ${trunc("${e}", 50)}")
        }
        @Expect(total == 1024000)
        client.close()
        done.waitUntilZero()
        serverTask.get()
    }

    @TestCase
    func case_timeout_micro_honored(): Unit {
        for (tv in [Duration.millisecond, Duration.millisecond * 10]) {
            let portRef = AtomicInt64(0)
            let ready = SyncCounter(1)
            let done = SyncCounter(1)
            let serverTask = spawn {
                let server = TcpServerSocket(bindAt: 0)
                try {
                    server.bind()
                    portRef.store(Int64((server.localAddress as IPSocketAddress).getOrThrow().port))
                    ready.dec()
                    let conn = server.accept(timeout: Some(Duration.second * 3))
                    sleep(Duration.millisecond * 15)
                    conn.write(Array<UInt8>(10, repeat: 0x55))
                    sleep(Duration.millisecond * 200)
                    conn.close()
                } catch (e: Exception) {
                    println("[case_timeout_micro_honored] server: ${trunc("${e}", 50)}")
                } finally {
                    server.close()
                    done.dec()
                }
            }
            ready.waitUntilZero()
            let client = TcpSocket("127.0.0.1", UInt16(portRef.load()))
            client.connect(timeout: Some(Duration.second * 2))
            client.readTimeout = Some(tv)
            var timeoutFired = false
            try {
                let _ = client.read(Array<UInt8>(64, repeat: 0))
            } catch (e: SocketTimeoutException) {
                timeoutFired = true
            }
            @Expect(timeoutFired)
            client.close()
            done.waitUntilZero()
            serverTask.get()
        }
        let server = TcpServerSocket(bindAt: 0)
        server.backlogSize = 8
        server.bind()
        let aport = (server.localAddress as IPSocketAddress).getOrThrow().port
        let c = TcpSocket("127.0.0.1", aport)
        spawn {
            sleep(Duration.millisecond * 15)
            try { c.connect(timeout: Some(Duration.second * 2)) } catch (e: Exception) { }
        }
        var acceptFired = false
        try {
            let conn = server.accept(timeout: Duration.millisecond)
            conn.close()
        } catch (e: SocketTimeoutException) {
            acceptFired = true
        }
        @Expect(acceptFired)
        c.close()
        server.close()
    }
}
