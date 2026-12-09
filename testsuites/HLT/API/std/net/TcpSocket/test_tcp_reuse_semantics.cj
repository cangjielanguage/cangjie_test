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
public class Test_TcpReuseSemantics {

    @TestCase
    func case_server_reuseaddr_default_off(): Unit {
        let srv = TcpServerSocket(bindAt: 0)
        @Expect(!srv.reuseAddress)
        @Expect(!srv.getSocketOptionBool(OptionLevel.SOCKET, OptionName.SO_REUSEADDR))
        srv.close()
    }

    @TestCase
    func case_reuseaddr_setter_os_readback(): Unit {
        let srv = TcpServerSocket(bindAt: 0)
        srv.reuseAddress = true
        @Expect(srv.reuseAddress)
        @Expect(srv.getSocketOptionBool(OptionLevel.SOCKET, OptionName.SO_REUSEADDR))
        srv.reuseAddress = false
        @Expect(!srv.reuseAddress)
        @Expect(!srv.getSocketOptionBool(OptionLevel.SOCKET, OptionName.SO_REUSEADDR))
        srv.close()
    }

    @TestCase
    func case_udp_double_bind_rejected(): Unit {
        let u1 = UdpSocket(bindAt: 0u16)
        u1.bind()
        let uport = saPort(u1.localAddress)
        @Expect(!u1.reuseAddress)
        let u2 = UdpSocket(bindAt: uport)
        var threw = false
        try {
            u2.bind()
        } catch (e: SocketException) {
            threw = true
        }
        @Expect(threw)
        u1.close()
        u2.close()
    }

    @TestCase
    func case_double_bind_first_binder_serves(): Unit {
        let a = TcpServerSocket(bindAt: 0)
        a.bind()
        let port = saPort(a.localAddress)
        let b = TcpServerSocket(bindAt: port)
        var bBound = false
        try {
            b.bind()
            bBound = true
        } catch (e: SocketException) {
            bBound = false
        }
        let ok = TcpSocket("127.0.0.1", port)
        ok.connect(timeout: Some(Duration.second * 3))
        ok.close()
        let accepted = AtomicInt64(0)
        let done = SyncCounter(1)
        let aTask = spawn {
            try {
                let conn = a.accept(timeout: Some(Duration.second * 3))
                accepted.fetchAdd(1)
                conn.close()
            } catch (e: Exception) {
                println("[case_double_bind_first_binder_serves] A: ${trunc("${e}", 50)}")
            } finally {
                done.dec()
            }
        }
        done.waitUntilZero()
        aTask.get()
        @Expect(accepted.load() == 1)
        a.close()
        if (bBound) {
            b.close()
        }
    }

    @TestCase
    func case_explicit_false_prevents_steal(): Unit {
        let a = TcpServerSocket(bindAt: 0)
        a.bind()
        let port = saPort(a.localAddress)
        let b = TcpServerSocket(bindAt: port)
        b.reuseAddress = false
        var threw = false
        try {
            b.bind()
        } catch (e: SocketException) {
            threw = true
        }
        @Expect(threw)
        if (!threw) {
            b.close()
        }
        a.close()
    }

    @TestCase
    func case_specific_bind_localaddr(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverTask = spawn {
            let a = TcpServerSocket(bindAt: IPSocketAddress(IPv4Address.parse("127.0.0.1"), 0))
            try {
                a.bind()
                let la = (a.localAddress as IPSocketAddress).getOrThrow()
                @Expect(la.address.toString() == "127.0.0.1")
                @Expect(la.port != 0)
                portRef.store(Int64(la.port))
                ready.dec()
                let conn = a.accept(timeout: Some(Duration.second * 3))
                conn.close()
            } catch (e: Exception) {
                println("[case_specific_bind_localaddr] server: ${trunc("${e}", 50)}")
            } finally {
                a.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        let c = TcpSocket("127.0.0.1", UInt16(portRef.load()))
        c.connect(timeout: Some(Duration.second * 3))
        c.close()
        done.waitUntilZero()
        serverTask.get()
    }
}
