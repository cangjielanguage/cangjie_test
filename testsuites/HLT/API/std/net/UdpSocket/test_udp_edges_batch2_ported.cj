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

@Test
public class Test_UdpEdgesBatch2Ported {

    @TestCase
    func case_resolve_host_forms(): Unit {
        @Expect(IPAddress.resolve("localhost.").size == 2)
        @Expect(IPAddress.resolve("LOCALHOST").size == 2)
        @Expect(IPAddress.resolve("").size == 0)
        @Expect(IPAddress.resolve(" ").size == 0)
    }

    @TestCase
    func case_tcp_host_trailing_dot(): Unit {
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
                conn.close()
            } catch (e: Exception) {
                println("[srv] ${trunc("${e}", 60)}")
            } finally {
                server.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        var connected = false
        let client = TcpSocket("localhost.", UInt16(portRef.load()))
        try {
            client.connect(timeout: Some(Duration.second * 2))
            connected = true
            client.close()
        } catch (e: Exception) {
            println("[cli] ${trunc(e.message, 60)}")
        }
        @Expect(connected)
        done.waitUntilZero()
        serverTask.get()
    }

    @TestCase
    func case_udp_after_close_matrix(): Unit {
        let u = UdpSocket(bindAt: 0)
        u.bind()
        let peer = IPSocketAddress.parse("127.0.0.1:9")
        u.close()
        var allClosed = true
        var allMsg = true
        try {
            u.send([1u8])
            allClosed = false
        } catch (e: SocketException) {
            allMsg = allMsg && e.message.contains("closed")
        }
        try {
            u.sendTo(peer, [1u8])
            allClosed = false
        } catch (e: SocketException) {
            allMsg = allMsg && e.message.contains("closed")
        }
        try {
            let _ = u.receive(Array<Byte>(16, repeat: 0u8))
            allClosed = false
        } catch (e: SocketException) {
            allMsg = allMsg && e.message.contains("closed")
        }
        try {
            let _ = u.receiveFrom(Array<Byte>(16, repeat: 0u8))
            allClosed = false
        } catch (e: SocketException) {
            allMsg = allMsg && e.message.contains("closed")
        }
        try {
            u.connect(peer)
            allClosed = false
        } catch (e: SocketException) {
            allMsg = allMsg && e.message.contains("closed")
        }
        try {
            u.disconnect()
            allClosed = false
        } catch (e: SocketException) {
            allMsg = allMsg && e.message.contains("closed")
        }
        @Expect(allClosed)
        @Expect(allMsg)
    }

    @TestCase
    func case_receive_empty_buffer_throws_socket_exception(): Unit {
        let u = UdpSocket(bindAt: 0)
        u.bind()
        u.connect(IPSocketAddress.parse("127.0.0.1:9"))
        var threwExpected = false
        var actualKind = "none"
        try {
            let _ = u.receive(Array<Byte>(0, repeat: 0u8))
        } catch (e: SocketException) {
            threwExpected = true
        } catch (e: IllegalArgumentException) {
            actualKind = "IllegalArgumentException: ${e.message}"
        }
        u.close()
        @Expect(threwExpected)
        println("[receive-empty] actual=${actualKind} (expected SocketException)")
    }

    @TestCase
    func case_connected_send_zero_length(): Unit {
        let rportRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let gotN = AtomicInt64(-1)
        let serverTask = spawn {
            let w = UdpSocket(bindAt: 0)
            try {
                w.bind()
                rportRef.store(Int64((w.localAddress as IPSocketAddress).getOrThrow().port))
                ready.dec()
                let buf = Array<Byte>(64, repeat: 0u8)
                w.receiveTimeout = Some(Duration.second * 3)
                let (_, n) = w.receiveFrom(buf)
                gotN.store(Int64(n))
            } catch (e: Exception) {
                println("[z-srv] ${trunc("${e}", 60)}")
            } finally {
                w.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        let u = UdpSocket(bindAt: 0)
        u.bind()
        u.connect(IPSocketAddress.parse("127.0.0.1:${rportRef.load()}"))
        u.send([1u8]) // control datagram, mainstream-legal
        var zeroOk = false
        try {
            u.send(Array<Byte>(0, repeat: 0u8))
            zeroOk = true
        } catch (e: Exception) {
            println("[z-cli] send([]) threw: ${trunc(e.message, 60)}")
        }
        u.close()
        done.waitUntilZero()
        serverTask.get()
        @Expect(zeroOk)
        @Expect(gotN.load() == 1)
    }

    @TestCase
    func case_receive_normal_control(): Unit {
        let rportRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverTask = spawn {
            let w = UdpSocket(bindAt: 0)
            try {
                w.bind()
                rportRef.store(Int64((w.localAddress as IPSocketAddress).getOrThrow().port))
                ready.dec()
                let buf = Array<Byte>(64, repeat: 0u8)
                w.receiveTimeout = Some(Duration.second * 3)
                let (sender, n) = w.receiveFrom(buf)
                w.sendTo(sender, buf[0..n])
            } catch (e: Exception) {
                println("[ctl-srv] ${trunc("${e}", 60)}")
            } finally {
                w.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        var got = false
        let u = UdpSocket(bindAt: 0)
        u.bind()
        u.connect(IPSocketAddress.parse("127.0.0.1:${rportRef.load()}"))
        u.send([7u8, 7u8])
        try {
            u.receiveTimeout = Some(Duration.second * 3)
            let n = u.receive(Array<Byte>(64, repeat: 0u8))
            got = n == 2
        } catch (e: Exception) {
            println("[ctl-cli] ${trunc(e.message, 60)}")
        }
        u.close()
        done.waitUntilZero()
        serverTask.get()
        @Expect(got)
    }
}
