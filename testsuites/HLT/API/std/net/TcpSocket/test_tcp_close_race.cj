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
public class Test_TcpCloseRace {

    @TestCase
    func case_close_wakes_accept(): Unit {
        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        let closer = spawn {
            sleep(Duration.millisecond * 500)
            server.close()
        }
        let start = DateTime.now()
        var woke = false
        try {
            let _ = server.accept(timeout: Some(Duration.second * 8))
        } catch (e: SocketTimeoutException) {
            woke = false
        } catch (e: SocketException) {
            woke = DateTime.now() - start < Duration.second * 3
        }
        @Expect(woke)
        closer.get()
    }

    @TestCase
    func case_close_wakes_connect(): Unit {
        let state = AtomicInt64(0)
        let elapsedMs = AtomicInt64(0)
        let done = SyncCounter(1)
        let client = TcpSocket("203.0.113.1", 9u16)
        let task = spawn {
            let t = DateTime.now()
            try {
                client.connect(timeout: Some(Duration.second * 8))
                state.store(1)
            } catch (e: Exception) {
                state.store(2)
            }
            elapsedMs.store(Int64((DateTime.now() - t) / Duration.millisecond))
            done.dec()
        }
        sleep(Duration.millisecond * 1200)
        var closedDuring = false
        if (state.load() == 0) {
            client.close()
            closedDuring = true
        }
        done.waitUntilZero()
        task.get()
        if (closedDuring) {
            @Expect(state.load() == 2)
            @Expect(elapsedMs.load() < 3000)
        } else {
            @Expect(true)
        }
    }

    @TestCase
    func case_close_wakes_write(): Unit {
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
                sleep(Duration.millisecond * 3000)
                conn.close()
            } finally {
                server.close()
            }
            done.dec()
        }
        ready.waitUntilZero()
        let client = TcpSocket("127.0.0.1", UInt16(portRef.load()))
        client.connect()
        client.writeTimeout = Some(Duration.second * 10)
        let closer = spawn {
            sleep(Duration.millisecond * 800)
            client.close()
        }
        let start = DateTime.now()
        var woke = false
        try {
            client.write(Array<Byte>(8 * 1024 * 1024, repeat: 7u8))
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
    func case_backlog_overflow_no_hang(): Unit {
        let server = TcpServerSocket(bindAt: 0)
        server.backlogSize = 1
        server.bind()
        let port = saPort(server.localAddress)
        var connected = 0
        let c1 = TcpSocket("127.0.0.1", port)
        let c2 = TcpSocket("127.0.0.1", port)
        try {
            c1.connect(timeout: Some(Duration.second * 3))
            connected += 1
        } catch (e: SocketException) {
        }
        try {
            c2.connect(timeout: Some(Duration.second * 3))
            connected += 1
        } catch (e: SocketException) {
        }
        sleep(Duration.millisecond * 1000)
        var accepted = 0
        try {
            while (true) {
                let _ = server.accept(timeout: Some(Duration.second * 1))
                accepted += 1
            }
        } catch (e: SocketTimeoutException) {
        }
        @Expect(connected == accepted)
        @Expect(connected > 0)
        c1.close()
        c2.close()
        server.close()
    }

    @TestCase
    func case_concurrent_double_close(): Unit {
        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        let port = saPort(server.localAddress)
        let c = TcpSocket("127.0.0.1", port)
        c.connect()
        let conn = server.accept()
        let outcomes = AtomicInt64(0)
        let t1 = spawn {
            try {
                c.close()
                outcomes.store(outcomes.load() + 1)
            } catch (e: SocketException) {
                outcomes.store(outcomes.load() + 1)
            }
        }
        let t2 = spawn {
            try {
                c.close()
                outcomes.store(outcomes.load() + 1)
            } catch (e: SocketException) {
                outcomes.store(outcomes.load() + 1)
            }
        }
        t1.get()
        t2.get()
        @Expect(outcomes.load() == 2)
        conn.close()
        server.close()
    }
}
