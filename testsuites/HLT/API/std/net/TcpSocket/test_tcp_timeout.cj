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
public class Test_TcpTimeout {

    @TestCase
    func case_accept_timeout(): Unit {
        let server = TcpServerSocket(bindAt: 0)
        server.reuseAddress = true
        server.bind()
        var caught = false
        try {
            let _ = server.accept(timeout: Some(Duration.millisecond * 300))
        } catch (e: SocketTimeoutException) {
            caught = true
            @Expect(e.message.size >= 0)
        }
        @Expect(caught)
        server.close()
    }

    @TestCase
    func case_read_timeout(): Unit {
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
                sleep(Duration.second)
                conn.close()
            } finally {
                server.close()
            }
            done.dec()
        }
        ready.waitUntilZero()
        let port = UInt16(portRef.load())

        let client = TcpSocket("127.0.0.1", port)
        client.connect()
        client.readTimeout = Some(Duration.millisecond * 300)
        let buf = Array<Byte>(16, repeat: 0)
        var caught = false
        try {
            let _ = client.read(buf)
        } catch (e: SocketTimeoutException) {
            caught = true
        }
        @Expect(caught)
        client.close()
        done.waitUntilZero()
        serverTask.get()
    }

    @TestCase
    func case_connect_refused(): Unit {
        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        let port = saPort(server.localAddress)
        server.close()
        sleep(Duration.millisecond * 100)

        let client = TcpSocket("127.0.0.1", port)
        var caught = false
        try {
            client.connect()
        } catch (e: SocketException) {
            caught = true
        }
        @Expect(caught)
        client.close()
    }

    @TestCase
    func case_connect_refused_with_timeout(): Unit {
        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        let port = saPort(server.localAddress)
        server.close()
        sleep(Duration.millisecond * 100)

        let client = TcpSocket("127.0.0.1", port)
        var refused = false
        try {
            client.connect(timeout: Some(Duration.second * 2))
        } catch (e: Exception) {
            refused = (e is SocketException) && !(e is SocketTimeoutException)
        }
        @Expect(refused)
        client.close()
    }

    @TestCase
    func case_exception_construction(): Unit {
        let e1 = SocketException()
        let e2 = SocketException("custom socket failure")
        @Expect(e2.message == "custom socket failure")
        let t1 = SocketTimeoutException()
        let t2 = SocketTimeoutException("custom timeout")
        @Expect(t2.message == "custom timeout")
        @Expect(e1 is SocketException)
        @Expect(t1 is SocketTimeoutException)
    }

    @TestCase
    func case_negative_timeout(): Unit {
        let client = TcpSocket("127.0.0.1", 0)
        var caughtRead = false
        try {
            client.readTimeout = Some(Duration.second * -1)
        } catch (e: IllegalArgumentException) {
            caughtRead = true
        }
        @Expect(caughtRead)
        var caughtWrite = false
        try {
            client.writeTimeout = Some(Duration.second * -1)
        } catch (e: IllegalArgumentException) {
            caughtWrite = true
        }
        @Expect(caughtWrite)
        client.close()
    }
}
