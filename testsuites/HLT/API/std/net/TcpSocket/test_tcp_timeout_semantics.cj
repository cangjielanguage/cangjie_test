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

func saPort(sa: SocketAddress): UInt16 {
    return (sa as IPSocketAddress).getOrThrow().port
}

@Test
public class Test_TcpTimeoutSemantics {

    @TestCase
    func case_zero_read_timeout_immediate(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverTask = spawn {
            let server = TcpServerSocket(bindAt: 0)
            try {
                server.bind()
                portRef.store(Int64(saPort(server.localAddress)))
                ready.dec()
                let conn = server.accept()
                sleep(Duration.millisecond * 1200)
                conn.close()
            } finally {
                server.close()
            }
            done.dec()
        }
        ready.waitUntilZero()
        let client = TcpSocket("127.0.0.1", UInt16(portRef.load()))
        client.connect()
        client.readTimeout = Some(Duration.Zero)
        let start = DateTime.now()
        var timedOut = false
        try {
            let _ = client.read(Array<Byte>(8, repeat: 0))
        } catch (e: SocketTimeoutException) {
            timedOut = true
        }
        @Expect(timedOut)
        @Expect(DateTime.now() - start < Duration.second)
        client.close()
        done.waitUntilZero()
        serverTask.get()
    }

    @TestCase
    func case_recover_after_read_timeout(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverTask = spawn {
            let server = TcpServerSocket(bindAt: 0)
            try {
                server.bind()
                portRef.store(Int64(saPort(server.localAddress)))
                ready.dec()
                let conn = server.accept()
                sleep(Duration.millisecond * 500)
                conn.write([9u8, 8u8, 7u8, 6u8, 5u8])
                let buf = Array<Byte>(16, repeat: 0)
                conn.readTimeout = Some(Duration.second * 2)
                conn.read(buf)
                conn.close()
            } finally {
                server.close()
            }
            done.dec()
        }
        ready.waitUntilZero()
        let client = TcpSocket("127.0.0.1", UInt16(portRef.load()))
        client.connect()
        client.readTimeout = Some(Duration.millisecond * 150)
        var timedOut = false
        try {
            let _ = client.read(Array<Byte>(16, repeat: 0))
        } catch (e: SocketTimeoutException) {
            timedOut = true
        }
        @Expect(timedOut)
        client.readTimeout = Some(Duration.second * 2)
        let buf = Array<Byte>(16, repeat: 0)
        @Expect(client.read(buf) == 5)
        @Expect(client.write([4u8, 3u8, 2u8, 1u8]) == ())
        client.close()
        done.waitUntilZero()
        serverTask.get()
    }

    @TestCase
    func case_close_wakes_blocked_reader(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverTask = spawn {
            let server = TcpServerSocket(bindAt: 0)
            try {
                server.bind()
                portRef.store(Int64(saPort(server.localAddress)))
                ready.dec()
                let conn = server.accept()
                sleep(Duration.millisecond * 2500)
                conn.close()
            } finally {
                server.close()
            }
            done.dec()
        }
        ready.waitUntilZero()
        let client = TcpSocket("127.0.0.1", UInt16(portRef.load()))
        client.connect()
        client.readTimeout = Some(Duration.second * 5)
        let closer = spawn {
            sleep(Duration.millisecond * 500)
            client.close()
        }
        let start = DateTime.now()
        var woke = false
        try {
            let _ = client.read(Array<Byte>(16, repeat: 0))
        } catch (e: SocketTimeoutException) {
            woke = false
        } catch (e: SocketException) {
            woke = DateTime.now() - start < Duration.second * 3
        }
        @Expect(woke)
        closer.get()
        done.waitUntilZero()
        serverTask.get()
    }

    @TestCase
    func case_write_timeout_data_not_delivered(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let markerCount = AtomicInt64(-1)
        let serverTask = spawn {
            let server = TcpServerSocket(bindAt: 0)
            try {
                server.bind()
                portRef.store(Int64(saPort(server.localAddress)))
                ready.dec()
                let conn = server.accept()
                sleep(Duration.millisecond * 2000)
                var n99: Int64 = 0
                let buf = Array<Byte>(65536, repeat: 0)
                conn.readTimeout = Some(Duration.second * 3)
                while (true) {
                    let n = conn.read(buf)
                    if (n <= 0) { break }
                    for (i in 0..n) {
                        if (buf[i] == 0x99) { n99 += 1 }
                    }
                }
                markerCount.store(n99)
                conn.close()
            } finally {
                server.close()
            }
            done.dec()
        }
        ready.waitUntilZero()
        let client = TcpSocket("127.0.0.1", UInt16(portRef.load()))
        client.connect()
        client.writeTimeout = Some(Duration.millisecond * 100)
        var w1threw = false
        try {
            client.write(Array<Byte>(8 * 1024 * 1024, repeat: 0x77))
        } catch (e: SocketTimeoutException) {
            w1threw = true
        }
        @Expect(w1threw)
        var w2threw = false
        try {
            client.write(Array<Byte>(8, repeat: 0x99))
        } catch (e: SocketTimeoutException) {
            w2threw = true
        } catch (e: Exception) {
            w2threw = true
        }
        @Expect(w2threw)
        client.close()
        done.waitUntilZero()
        serverTask.get()
        @Expect(markerCount.load() == 0)
    }

    @TestCase
    func case_zero_write_nonstalling_completes(): Unit {
        let recvTotal = AtomicInt64(-1)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let portRef = AtomicInt64(0)
        let serverTask = spawn {
            let server = TcpServerSocket(bindAt: 0)
            try {
                server.bind()
                portRef.store(Int64(saPort(server.localAddress)))
                ready.dec()
                let conn = server.accept()
                sleep(Duration.millisecond * 300)
                var total: Int64 = 0
                let buf = Array<Byte>(4096, repeat: 0u8)
                conn.readTimeout = Some(Duration.second * 3)
                while (true) {
                    let n = conn.read(buf)
                    if (n <= 0) { break }
                    total += n
                }
                recvTotal.store(total)
                conn.close()
            } finally {
                server.close()
            }
            done.dec()
        }
        ready.waitUntilZero()
        let client = TcpSocket("127.0.0.1", UInt16(portRef.load()))
        client.connect()
        client.writeTimeout = Some(Duration.Zero)
        let start = DateTime.now()
        var threw = false
        try {
            client.write([1u8, 2u8, 3u8, 4u8, 5u8])
        } catch (e: SocketTimeoutException) {
            threw = true
        } catch (e: SocketException) {
            threw = true
        }
        @Expect(!threw)
        @Expect(DateTime.now() - start < Duration.second)
        var emptyThrew = false
        try {
            client.write(Array<Byte>(0, repeat: 0u8))
        } catch (e: Exception) {
            emptyThrew = true
        }
        @Expect(!emptyThrew)
        client.writeTimeout = Some(Duration.second * 2)
        client.write([6u8, 7u8, 8u8])
        client.close()
        done.waitUntilZero()
        serverTask.get()
        @Expect(recvTotal.load() == 8)
    }

    @TestCase
    func case_zero_write_timeout_no_delivery(): Unit {
        let markerCount = AtomicInt64(-1)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let portRef = AtomicInt64(0)
        let serverTask = spawn {
            let server = TcpServerSocket(bindAt: 0)
            try {
                server.bind()
                portRef.store(Int64(saPort(server.localAddress)))
                ready.dec()
                let conn = server.accept()
                sleep(Duration.millisecond * 500)
                var nAA: Int64 = 0
                let buf = Array<Byte>(65536, repeat: 0u8)
                conn.readTimeout = Some(Duration.second * 3)
                while (true) {
                    let n = conn.read(buf)
                    if (n <= 0) { break }
                    for (i in 0..n) {
                        if (buf[i] == 0xaau8) { nAA += 1 }
                    }
                }
                markerCount.store(nAA)
                conn.close()
            } finally {
                server.close()
            }
            done.dec()
        }
        ready.waitUntilZero()
        let client = TcpSocket("127.0.0.1", UInt16(portRef.load()))
        client.connect()
        client.writeTimeout = Some(Duration.Zero)
        let start = DateTime.now()
        var timedOut = false
        try {
            client.write(Array<Byte>(4 * 1024 * 1024, repeat: 0xaau8))
        } catch (e: SocketTimeoutException) {
            timedOut = true
        }
        @Expect(timedOut)
        @Expect(DateTime.now() - start < Duration.second * 2)
        client.close()
        done.waitUntilZero()
        serverTask.get()
        @Expect(markerCount.load() == 0)
    }
}
