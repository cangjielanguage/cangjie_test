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
public class Test_TcpEdgeCases {

    @TestCase
    func case_write_after_close(): Unit {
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
                sleep(Duration.millisecond * 300)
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
        client.close()
        var writeCaught = false
        try {
            client.write([1, 2, 3])
        } catch (e: SocketException) {
            writeCaught = true
        }
        @Expect(writeCaught)
        var readCaught = false
        try {
            let _ = client.read(Array<Byte>(8, repeat: 0))
        } catch (e: SocketException) {
            readCaught = true
        }
        @Expect(readCaught)
        done.waitUntilZero()
        serverTask.get()
    }

    @TestCase
    func case_remote_address_unconnected(): Unit {
        let client = TcpSocket("127.0.0.1", 0)
        var raCaught = false
        try {
            let _ = client.remoteAddress
        } catch (e: SocketException) {
            raCaught = true
        }
        @Expect(raCaught)
        var notBound = false
        try {
            let _ = client.localAddress
        } catch (e: SocketException) {
            notBound = true
        }
        @Expect(notBound)
        client.close()
    }

    @TestCase
    func case_double_close(): Unit {
        let client = TcpSocket("127.0.0.1", 0)
        client.close()
        client.close()
        @Expect(client.isClosed())
        let server = TcpServerSocket(bindAt: 0)
        server.close()
        server.close()
        @Expect(server.isClosed())
    }

    @TestCase
    func case_accept_after_close(): Unit {
        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        server.close()
        var caught = false
        try {
            let _ = server.accept()
        } catch (e: SocketException) {
            caught = true
        }
        @Expect(caught)
    }

    @TestCase
    func case_double_bind(): Unit {
        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        var caught = false
        try {
            server.bind()
        } catch (e: SocketException) {
            caught = true
        }
        @Expect(caught)
        server.close()
    }

    @TestCase
    func case_linger_edges(): Unit {
        let client = TcpSocket("127.0.0.1", 0)
        client.linger = Some(Duration.Zero)
        @Expect(client.linger == Some(Duration.Zero))
        client.linger = Some(Duration.second * 2)
        @Expect(client.linger == Some(Duration.second * 2))
        var caught = false
        try {
            client.linger = Some(Duration.second * -1)
        } catch (e: IllegalArgumentException) {
            caught = true
        }
        @Expect(caught)
        client.close()
    }

    @TestCase
    func case_buffer_size_zero_rejected(): Unit {
        let client = TcpSocket("127.0.0.1", 0)
        var c1 = false
        try {
            client.receiveBufferSize = 0
        } catch (e: IllegalArgumentException) {
            c1 = true
        }
        @Expect(c1)
        var c2 = false
        try {
            client.receiveBufferSize = -1024
        } catch (e: IllegalArgumentException) {
            c2 = true
        }
        @Expect(c2)
        var c3 = false
        try {
            client.sendBufferSize = -1024
        } catch (e: IllegalArgumentException) {
            c3 = true
        }
        @Expect(c3)
        client.close()
    }

    @TestCase
    func case_max_port(): Unit {
        let server = TcpServerSocket(bindAt: 65535)
        server.reuseAddress = true
        var bound = false
        var reported: UInt16 = 0
        try {
            server.bind()
            bound = true
            reported = saPort(server.localAddress)
        } catch (e: SocketException) {
            bound = false
        }
        if (bound) {
            @Expect(reported == 65535)
        }
        server.close()
    }

    @TestCase
    func case_accept_zero_timeout(): Unit {
        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        let start = DateTime.now()
        var timedOut = false
        try {
            let _ = server.accept(timeout: Some(Duration.Zero))
        } catch (e: SocketTimeoutException) {
            timedOut = true
        }
        let elapsed = DateTime.now() - start
        @Expect(timedOut)
        @Expect(elapsed < Duration.second)
        server.close()
    }

    @TestCase
    func case_read_after_peer_close(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let peerClosed = SyncCounter(1)
        let serverTask = spawn {
            let server = TcpServerSocket(bindAt: 0)
            try {
                server.bind()
                portRef.store(Int64(saPort(server.localAddress)))
                ready.dec()
                let conn = server.accept()
                conn.close()
                peerClosed.dec()
            } finally {
                server.close()
            }
        }
        ready.waitUntilZero()
        let port = UInt16(portRef.load())

        let client = TcpSocket("127.0.0.1", port)
        client.connect()
        peerClosed.waitUntilZero()
        sleep(Duration.millisecond * 200)
        let buf = Array<Byte>(16, repeat: 0)
        let n = client.read(buf)
        @Expect(n == 0)
        client.close()
        serverTask.get()
    }

    @TestCase
    func case_tcp_double_connect(): Unit {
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
                sleep(Duration.millisecond * 300)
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
        var caught = false
        try {
            client.connect()
        } catch (e: SocketException) {
            caught = true
        }
        @Expect(caught)
        client.close()
        done.waitUntilZero()
        serverTask.get()
    }

    @TestCase
    func case_connect_localhost_hostname(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverEchoOk = AtomicBool(false)
        let serverTask = spawn {
            let server = TcpServerSocket(bindAt: 0)
            try {
                server.bind()
                portRef.store(Int64(saPort(server.localAddress)))
                ready.dec()
                let conn = server.accept()
                let buf = Array<Byte>(16, repeat: 0)
                let n = conn.read(buf)
                serverEchoOk.store(n == 2 && buf[0] == 42 && buf[1] == 43)
                conn.close()
            } finally {
                server.close()
            }
            done.dec()
        }
        ready.waitUntilZero()
        let port = UInt16(portRef.load())

        let client = TcpSocket("localhost", port)
        client.connect()
        client.write([42, 43])
        client.close()
        done.waitUntilZero()
        serverTask.get()
        @Expect(serverEchoOk.load())
    }

    @TestCase
    func case_ipv6_loopback(): Unit {
        let serverAddr = IPSocketAddress.parse("[::1]:0")
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverEchoOk = AtomicBool(false)
        let serverTask = spawn {
            let server = TcpServerSocket(bindAt: serverAddr)
            try {
                server.bind()
                portRef.store(Int64(saPort(server.localAddress)))
                ready.dec()
                let conn = server.accept()
                let buf = Array<Byte>(16, repeat: 0)
                let n = conn.read(buf)
                serverEchoOk.store(n == 3 && buf[0] == 1 && buf[1] == 2 && buf[2] == 3)
                conn.write(buf[0..n])
                conn.close()
            } finally {
                server.close()
            }
            done.dec()
        }
        ready.waitUntilZero()
        let port = UInt16(portRef.load())

        let client = TcpSocket("::1", port)
        client.connect()
        @Expect(client.remoteAddress == IPSocketAddress.parse("[::1]:${port}"))
        client.write([1, 2, 3])
        let rbuf = Array<Byte>(16, repeat: 0)
        let rn = client.read(rbuf)
        @Expect(rn == 3)
        client.close()
        done.waitUntilZero()
        serverTask.get()
        @Expect(serverEchoOk.load())
    }

    @TestCase
    func case_connect_port_zero(): Unit {
        let client = TcpSocket("127.0.0.1", 0)
        var caught = false
        try {
            client.connect(timeout: Some(Duration.second * 2))
        } catch (e: Exception) {
            caught = true
        }
        @Expect(caught)
        client.close()
    }

    @TestCase
    func case_tcp_equality(): Unit {
        let a = TcpSocket("127.0.0.1", 0)
        let b = TcpSocket("127.0.0.1", 0)
        @Expect(a != b)
        @Expect(a.hashCode() != 0 || b.hashCode() != 0)
        @Expect(a.hashCode() == a.hashCode())
        a.close()
        b.close()
    }
}
