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

func trunc(s: String, n: Int64): String {
    return if (s.size <= n) { s } else { s[0..n] }
}

@Test
public class Test_TcpStatePorted {

    @TestCase
    func case_fresh_socket_contract(): Unit {
        let fresh = TcpSocket("127.0.0.1", 0)
        var laThrew = false
        try {
            let _ = fresh.localAddress
        } catch (e: SocketException) {
            laThrew = true
        }
        @Expect(laThrew)
        @Expect(fresh.noDelay)
        @Expect(fresh.getSocketOptionIntNative(OptionLevel.TCP, OptionName.TCP_NODELAY) == 1)
        @Expect(fresh.keepAlive == None)
        @Expect(fresh.readTimeout == None)
        fresh.close()
    }

    @TestCase
    func case_failed_connect_localaddr_consistent(): Unit {
        let doomed = TcpServerSocket(bindAt: 0)
        doomed.bind()
        let dport = saPort(doomed.localAddress)
        doomed.close()
        let victim = TcpSocket("127.0.0.1", dport)
        var connectThrew = false
        try {
            victim.connect(timeout: Some(Duration.second * 2))
        } catch (e: Exception) {
            connectThrew = true
        }
        @Expect(connectThrew)
        var gotAddr = false
        var threwKind = ""
        try {
            let la = (victim.localAddress as IPSocketAddress).getOrThrow()
            @Expect(la.address.toString() == "127.0.0.1")
            @Expect(la.port != 0)
            gotAddr = true
        } catch (e: Exception) {
            threwKind = trunc("${e}", 60)
        }
        @Expect(gotAddr)
        if (!gotAddr) {
            println("[red pin issue-15] localAddress after failed connect threw: ${threwKind}")
        }
        victim.close()
    }

    @TestCase
    func case_peer_close_getters_stable(): Unit {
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
                sleep(Duration.millisecond * 200)
                conn.close()
            } catch (e: Exception) {
                println("[case_peer_close_getters_stable] server: ${trunc("${e}", 50)}")
            } finally {
                server.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        let client = TcpSocket("127.0.0.1", UInt16(portRef.load()))
        client.connect(timeout: Some(Duration.second * 2))
        done.waitUntilZero()
        serverTask.get()
        let eof = client.read(Array<UInt8>(1, repeat: 0))
        @Expect(eof == 0)
        let la = (client.localAddress as IPSocketAddress).getOrThrow()
        @Expect(la.address.toString() == "127.0.0.1")
        @Expect(la.port != 0)
        let ra = (client.remoteAddress as IPSocketAddress).getOrThrow()
        @Expect(ra.port == UInt16(portRef.load()))
        @Expect(client.noDelay)
        client.close()
    }

    @TestCase
    func case_server_prebind_localaddr(): Unit {
        let v = TcpServerSocket(bindAt: 0)
        let pre = (v.localAddress as IPSocketAddress).getOrThrow()
        @Expect(pre.address.toString() == "0.0.0.0")
        @Expect(pre.port == 0)
        v.bind()
        let bound = (v.localAddress as IPSocketAddress).getOrThrow()
        @Expect(bound.port != 0)
        v.close()
        var threw = false
        try {
            let _ = v.localAddress
        } catch (e: SocketException) {
            threw = true
        }
        @Expect(threw)
    }

    @TestCase
    func case_udp_lifecycle_contract(): Unit {
        let peer = UdpSocket(bindAt: 0u16)
        peer.bind()
        let u = UdpSocket(bindAt: 0u16)
        let pre = (u.localAddress as IPSocketAddress).getOrThrow()
        @Expect(pre.address.toString() == "0.0.0.0")
        @Expect(pre.port == 0)
        u.bind()
        let bound = (u.localAddress as IPSocketAddress).getOrThrow()
        @Expect(bound.port != 0)
        @Expect(u.remoteAddress.isNone())
        u.connect(IPSocketAddress(IPv4Address.parse("127.0.0.1"), saPort(peer.localAddress)))
        let ra = u.remoteAddress
        @Expect(ra.isSome())
        @Expect((ra.getOrThrow() as IPSocketAddress).getOrThrow().port == saPort(peer.localAddress))
        u.disconnect()
        @Expect(u.remoteAddress.isNone())
        let after = (u.localAddress as IPSocketAddress).getOrThrow()
        @Expect(after.port == bound.port)
        u.close()
        peer.close()
    }

    @TestCase
    func case_empty_host_constructor_throws(): Unit {
        var threw = false
        var msg = ""
        try {
            let _ = TcpSocket("", 80)
        } catch (e: Exception) {
            threw = true
            msg = "${e}"
        }
        @Expect(threw)
        @Expect(msg.contains("Failed to resolve"))
    }

    @TestCase
    func case_v6_specific_bind(): Unit {
        let srv = TcpServerSocket(bindAt: IPSocketAddress(IPv6Address.parse("::1"), 0))
        srv.bind()
        let la = (srv.localAddress as IPSocketAddress).getOrThrow()
        @Expect(la.address.toString() == "::1")
        @Expect(la.port != 0)
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverTask = spawn {
            try {
                portRef.store(Int64(((srv.localAddress as IPSocketAddress).getOrThrow()).port))
                ready.dec()
                let conn = srv.accept(timeout: Some(Duration.second * 3))
                conn.close()
            } catch (e: Exception) {
                println("[case_v6_specific_bind] server: ${trunc("${e}", 50)}")
            } finally {
                done.dec()
            }
        }
        ready.waitUntilZero()
        let c = TcpSocket("::1", UInt16(portRef.load()))
        c.connect(timeout: Some(Duration.second * 2))
        c.close()
        done.waitUntilZero()
        serverTask.get()
        srv.close()
    }

    @TestCase
    func case_hostname_multicandidate_fallback(): Unit {
        let r = IPAddress.resolve("localhost")
        @Expect(r.size == 2)
        let srv = TcpServerSocket(bindAt: IPSocketAddress(IPv6Address.parse("::1"), 0))
        srv.bind()
        let p6 = (srv.localAddress as IPSocketAddress).getOrThrow().port
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverTask = spawn {
            try {
                portRef.store(Int64(((srv.localAddress as IPSocketAddress).getOrThrow()).port))
                ready.dec()
                let conn = srv.accept(timeout: Some(Duration.second * 3))
                conn.close()
            } catch (e: Exception) {
                println("[case_hostname_multicandidate_fallback] server: ${trunc("${e}", 50)}")
            } finally {
                done.dec()
            }
        }
        ready.waitUntilZero()
        let c = TcpSocket("localhost", UInt16(portRef.load()))
        var connected = false
        try {
            c.connect(timeout: Some(Duration.second * 2))
            connected = true
            c.close()
        } catch (e: Exception) {
            connected = false
        }
        @Expect(connected)
        done.waitUntilZero()
        serverTask.get()
        srv.close()
    }

    @TestCase
    func case_refused_loop_fastfail_canary(): Unit {
        let doomed = TcpServerSocket(bindAt: 0)
        doomed.bind()
        let dport = saPort(doomed.localAddress)
        doomed.close()
        var fastFails = 0
        for (i in 0..50) {
            let c = TcpSocket("127.0.0.1", dport)
            try {
                c.connect()
            } catch (e: SocketException) {
                if ("${e}".contains("10061")) {
                    fastFails += 1
                }
            }
            c.close()
        }
        @Expect(fastFails == 50)
    }

    @TestCase
    func case_dual_stack_v6only_lock(): Unit {
        let s6 = TcpServerSocket(bindAt: IPSocketAddress.parse("[::]:0"))
        s6.bind()
        let port6 = saPort(s6.localAddress)
        let c6 = TcpSocket("::1", port6)
        c6.connect()
        let conn6 = s6.accept()
        c6.close()
        conn6.close()
        var refused = false
        try {
            let c4 = TcpSocket("127.0.0.1", port6)
            c4.connect()
            c4.close()
        } catch (e: SocketException) {
            refused = "${e}".contains("10061")
        }
        @Expect(refused)
        s6.close()
    }
}
