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

@Test
public class Test_TcpConcurrencyPorted {

    @TestCase
    func case_concurrent_write_guard(): Unit {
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
                sleep(Duration.millisecond * 400) // do NOT drain: A's write blocks
                var total: Int64 = 0
                var aa: Int64 = 0
                var bb: Int64 = 0
                var bbRuns = 0
                var last: UInt8 = 255
                let buf = Array<UInt8>(65536, repeat: 0)
                while (total < 8389608) {
                    let n = conn.read(buf)
                    if (n <= 0) {
                        break
                    }
                    total += n
                    for (i in 0..n) {
                        let b = buf[i]
                        if (b == 0xAA) {
                            aa += 1
                        } else if (b == 0xBB) {
                            bb += 1
                        }
                        if (b != last) {
                            if (b == 0xBB && last != 0xBB) {
                                bbRuns += 1
                            }
                            last = b
                        }
                    }
                }
                println("[W] observed: total=${total} aa=${aa} bb=${bb} bbRuns=${bbRuns}")
                let rejected = (total == 8388608 && aa == 8388608 && bb == 0)
                let admitted = (total == 8389608 && aa == 8388608 && bb == 1000 && bbRuns == 1)
                @Expect(rejected || admitted)
                conn.close()
            } catch (e: Exception) {
                println("[case_concurrent_write_guard] server: ${trunc("${e}", 50)}")
            } finally {
                server.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        let client = TcpSocket("127.0.0.1", UInt16(portRef.load()))
        client.connect(timeout: Some(Duration.second * 3))
        let doneW = SyncCounter(2)
        let wa = spawn {
            var threw = ""
            try {
                client.write(Array<UInt8>(8388608, repeat: 0xAA))
            } catch (e: Exception) {
                threw = trunc("${e}", 50)
            }
            doneW.dec()
            if (threw != "") {
                println("[case_concurrent_write_guard] writerA: ${threw}")
            }
        }
        let wb = spawn {
            sleep(Duration.millisecond * 100)
            var hitGuard = false
            try {
                client.write(Array<UInt8>(1000, repeat: 0xBB))
            } catch (e: IllegalStateException) {
                hitGuard = true
            }
            println("[W] writerB: hitGuard=${hitGuard}")
            doneW.dec()
        }
        doneW.waitUntilZero()
        wa.get()
        wb.get()
        client.close()
        done.waitUntilZero()
        serverTask.get()
    }

    @TestCase
    func case_concurrent_read_guard(): Unit {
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
                sleep(Duration.millisecond * 400) // hold data back: A's read blocks
                conn.write(Array<UInt8>(1000, repeat: 0x77))
                sleep(Duration.millisecond * 300)
                conn.close()
            } catch (e: Exception) {
                println("[case_concurrent_read_guard] server: ${trunc("${e}", 50)}")
            } finally {
                server.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        let client = TcpSocket("127.0.0.1", UInt16(portRef.load()))
        client.connect(timeout: Some(Duration.second * 3))
        client.readTimeout = Some(Duration.second * 5)
        let doneR = SyncCounter(1)
        let r2 = spawn {
            sleep(Duration.millisecond * 100)
            var guardHit = false
            try {
                let _ = client.read(Array<UInt8>(64, repeat: 0))
            } catch (e: IllegalStateException) {
                guardHit = true
            }
            @Expect(guardHit)
            doneR.dec()
        }
        var total: Int64 = 0
        try {
            let buf = Array<UInt8>(4096, repeat: 0)
            total += client.read(buf)
            doneR.waitUntilZero()
            while (true) {
                let n = client.read(buf)
                if (n <= 0) {
                    break
                }
                total += n
            }
        } catch (e: Exception) {
            println("[case_concurrent_read_guard] readerA: ${trunc("${e}", 50)}")
        }
        r2.get()
        @Expect(total == 1000)
        client.close()
        done.waitUntilZero()
        serverTask.get()
    }

    @TestCase
    func case_concurrent_accept_guard(): Unit {
        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        let port = saPort(server.localAddress)
        let guardHits = AtomicInt64(0)
        let accepted = AtomicInt64(0)
        let done = SyncCounter(3)
        let a1 = spawn {
            var threw = ""
            try {
                let conn = server.accept(timeout: Some(Duration.second * 4))
                accepted.fetchAdd(1)
                conn.close()
            } catch (e: Exception) {
                threw = trunc("${e}", 50)
            }
            done.dec()
            if (threw != "") {
                println("[case_concurrent_accept_guard] a1: ${threw}")
            }
        }
        sleep(Duration.millisecond * 100) // let a1 enter its blocking accept
        for (t in 0..2) {
            spawn {
                var guardHit = false
                try {
                    let _ = server.accept(timeout: Some(Duration.second * 4))
                } catch (e: IllegalStateException) {
                    guardHit = true
                }
                if (guardHit) {
                    guardHits.fetchAdd(1)
                }
                done.dec()
            }
        }
        let client = TcpSocket("127.0.0.1", port)
        client.connect(timeout: Some(Duration.second * 3))
        client.close()
        done.waitUntilZero()
        a1.get()
        @Expect(accepted.load() == 1)
        @Expect(guardHits.load() == 2)
        server.close()
    }

    @TestCase
    func case_concurrent_connect_ok(): Unit {
        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        let port = saPort(server.localAddress)
        let okCount = AtomicInt64(0)
        let doneC = SyncCounter(8)
        for (t in 0..8) {
            spawn {
                try {
                    let c = TcpSocket("127.0.0.1", port)
                    c.connect(timeout: Some(Duration.second * 4))
                    okCount.fetchAdd(1)
                    sleep(Duration.millisecond * 50)
                    c.close()
                } catch (e: Exception) {
                    println("[case_concurrent_connect_ok] client${t}: ${trunc("${e}", 50)}")
                }
                doneC.dec()
            }
        }
        let accepted = AtomicInt64(0)
        for (i in 0..8) {
            let conn = server.accept(timeout: Some(Duration.second * 5))
            accepted.fetchAdd(1)
            conn.close()
        }
        doneC.waitUntilZero()
        @Expect(okCount.load() == 8)
        @Expect(accepted.load() == 8)
        server.close()
    }
}
