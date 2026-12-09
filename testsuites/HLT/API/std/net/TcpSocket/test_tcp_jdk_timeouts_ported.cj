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
public class Test_TcpJdkTimeoutsPorted {

    @TestCase
    func case_backlog_large_windows(): Unit {
        let server = TcpServerSocket(bindAt: 0)
        server.backlogSize = 242
        server.bind()
        let port = saPort(server.localAddress)
        var ok = 0
        for (i in 1..242) {
            let c = TcpSocket("127.0.0.1", port)
            try {
                c.connect()
                ok += 1
            } catch (e: Exception) {
            }
            c.close()
        }
        @Expect(ok >= 237)
        server.close()
    }

    @TestCase
    func case_backlog_huge_and_negative(): Unit {
        let s1 = TcpServerSocket(bindAt: 0)
        s1.backlogSize = 65536
        s1.bind()
        s1.close()
        let s2 = TcpServerSocket(bindAt: 0)
        s2.backlogSize = 100000
        s2.bind()
        s2.close()
        let s3 = TcpServerSocket(bindAt: 0)
        var negRejected = false
        try {
            s3.backlogSize = -1
        } catch (e: IllegalArgumentException) {
            negRejected = true
        }
        @Expect(negRejected)
        let s4 = TcpServerSocket(bindAt: 0)
        var zeroRejected = false
        try {
            s4.backlogSize = 0
        } catch (e: IllegalArgumentException) {
            zeroRejected = true
        }
        @Expect(zeroRejected)
    }

    @TestCase
    func case_timeout_none_reset_recovery(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let st = spawn {
            let server = TcpServerSocket(bindAt: 0)
            try {
                server.bind()
                portRef.store(Int64(saPort(server.localAddress)))
                ready.dec()
                let conn = server.accept(timeout: Some(Duration.second * 3))
                sleep(Duration.millisecond * 300)
                conn.write([99u8])
                sleep(Duration.millisecond * 300)
                conn.close()
            } catch (e: Exception) {
                println("[none-reset-srv] ${e}")
            } finally {
                done.dec()
            }
        }
        ready.waitUntilZero()
        let c = TcpSocket("127.0.0.1", UInt16(portRef.load()))
        c.connect(timeout: Some(Duration.second * 2))
        c.readTimeout = Some(Duration.millisecond * 200)
        var timedThrew = false
        try {
            let _ = c.read(Array<Byte>(1, repeat: 0u8))
        } catch (e: SocketTimeoutException) {
            timedThrew = true
        }
        @Expect(timedThrew)
        c.readTimeout = None
        let wd = spawn {
            sleep(Duration.second * 5)
            try { c.close() } catch (e: Exception) { }
        }
        var gotData = false
        var staleDeadline = false
        let t0 = DateTime.now()
        try {
            let n = c.read(Array<Byte>(1, repeat: 0u8))
            gotData = (n == 1)
        } catch (e: SocketTimeoutException) {
            staleDeadline = true
        } catch (e: Exception) {
        }
        @Expect(gotData)
        @Expect(!staleDeadline)
        @Expect(DateTime.now() - t0 < Duration.second * 4)
        c.close()  // watchdog close at 5s is then a no-op (double-close safe)
        done.waitUntilZero()
        st.get()

        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        let aport = saPort(server.localAddress)
        var acceptTimedOut = false
        try {
            let _ = server.accept(timeout: Some(Duration.millisecond * 200))
        } catch (e: SocketTimeoutException) {
            acceptTimedOut = true
        }
        @Expect(acceptTimedOut)
        let wd2 = spawn {
            sleep(Duration.second * 5)
            try { server.close() } catch (e: Exception) { }
        }
        let conn = spawn {
            sleep(Duration.millisecond * 300)
            let cc = TcpSocket("127.0.0.1", aport)
            try { cc.connect() } catch (e: Exception) { println("[none-reset-conn] ${e}") }
        }
        var accepted = false
        var staleAcceptDeadline = false
        let t1 = DateTime.now()
        try {
            let a = server.accept()
            accepted = true
            a.close()
        } catch (e: SocketTimeoutException) {
            staleAcceptDeadline = true
        } catch (e: Exception) {
        }
        @Expect(accepted)
        @Expect(!staleAcceptDeadline)
        @Expect(DateTime.now() - t1 < Duration.second * 4)
        conn.get()
        server.close()  // watchdog close at 5s is then a no-op (double-close safe)
    }

    @TestCase
    func case_timeout_duration_accuracy(): Unit {
        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        let t0 = DateTime.now()
        var acceptThrew = false
        try {
            let _ = server.accept(timeout: Some(Duration.millisecond * 1000))
        } catch (e: SocketTimeoutException) {
            acceptThrew = true
        }
        let acceptMs = (DateTime.now() - t0).toMilliseconds()
        @Expect(acceptThrew)
        @Expect(acceptMs >= 800)
        @Expect(acceptMs <= 4000)
        server.close()

        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let st = spawn {
            let srv = TcpServerSocket(bindAt: 0)
            try {
                srv.bind()
                portRef.store(Int64(saPort(srv.localAddress)))
                ready.dec()
                let conn = srv.accept(timeout: Some(Duration.second * 3))
                sleep(Duration.millisecond * 2500)
                conn.close()
            } catch (e: Exception) {
                println("[duration-srv] ${e}")
            } finally {
                done.dec()
            }
        }
        ready.waitUntilZero()
        let c = TcpSocket("127.0.0.1", UInt16(portRef.load()))
        c.connect(timeout: Some(Duration.second * 2))
        c.readTimeout = Some(Duration.millisecond * 1000)
        let t1 = DateTime.now()
        var readThrew = false
        try {
            let _ = c.read(Array<Byte>(1, repeat: 0u8))
        } catch (e: SocketTimeoutException) {
            readThrew = true
        }
        let readMs = (DateTime.now() - t1).toMilliseconds()
        @Expect(readThrew)
        @Expect(readMs >= 800)
        @Expect(readMs <= 4000)
        c.close()
        done.waitUntilZero()
        st.get()
    }
}
