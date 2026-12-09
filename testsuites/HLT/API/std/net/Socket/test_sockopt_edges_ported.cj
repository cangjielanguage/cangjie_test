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
public class Test_SockoptEdgesPorted {

    @TestCase
    func case_tcp_after_close_getters_throw(): Unit {
        let srv = TcpServerSocket(bindAt: 0)
        srv.bind()
        let tcp = TcpSocket("127.0.0.1", saPort(srv.localAddress))
        tcp.connect(timeout: Some(Duration.second * 2))
        tcp.noDelay = true
        tcp.linger = Some(Duration.second * 2)
        tcp.receiveBufferSize = 32768
        tcp.close()
        var closedThrows = 0
        let checks: Array<() -> Unit> = [
            { => let _ = tcp.noDelay },
            { => let _ = tcp.linger },
            { => let _ = tcp.receiveBufferSize },
            { => let _ = tcp.sendBufferSize },
            { => let _ = tcp.readTimeout },
            { => let _ = tcp.keepAlive },
            { => let _ = tcp.localAddress }
        ]
        for (check in checks) {
            var threw = false
            try {
                check()
            } catch (e: SocketException) {
                threw = true
            }
            if (threw) {
                closedThrows += 1
            }
        }
        @Expect(closedThrows == 7)
        srv.close()
    }

    @TestCase
    func case_udp_after_close_getters_throw(): Unit {
        let u = UdpSocket(bindAt: 0u16)
        u.bind()
        u.receiveBufferSize = 4096
        u.close()
        var closedThrows = 0
        let checks: Array<() -> Unit> = [
            { => let _ = u.receiveBufferSize },
            { => let _ = u.sendBufferSize },
            { => let _ = u.receiveTimeout },
            { => let _ = u.localAddress }
        ]
        for (check in checks) {
            var threw = false
            try {
                check()
            } catch (e: SocketException) {
                threw = true
            }
            if (threw) {
                closedThrows += 1
            }
        }
        @Expect(closedThrows == 4)
    }

    @TestCase
    func case_intnative_range_guards(): Unit {
        let tcp = TcpSocket("127.0.0.1", 0)
        var overflow = false
        try {
            tcp.setSocketOptionIntNative(OptionLevel.SOCKET, OptionName.SO_RCVBUF, 9223372036854775807)
        } catch (e: OverflowException) {
            overflow = true
        }
        @Expect(overflow)
        tcp.setSocketOptionIntNative(OptionLevel.TCP, OptionName.TCP_NODELAY, -1)
        @Expect(tcp.getSocketOptionIntNative(OptionLevel.TCP, OptionName.TCP_NODELAY) == 1)
        tcp.setSocketOptionIntNative(OptionLevel.TCP, OptionName.TCP_NODELAY, 0)
        @Expect(tcp.getSocketOptionIntNative(OptionLevel.TCP, OptionName.TCP_NODELAY) == 0)
        for (bad in [-5, 256]) {
            var threw = false
            try {
                tcp.setSocketOptionIntNative(OptionLevel.IP, OptionName.IP_TTL, IntNative(bad))
            } catch (e: SocketException) {
                threw = true
            }
            @Expect(threw)
        }
        tcp.setSocketOptionIntNative(OptionLevel.IP, OptionName.IP_TTL, 0)
        @Expect(tcp.getSocketOptionIntNative(OptionLevel.IP, OptionName.IP_TTL) == 0)
        tcp.setSocketOptionIntNative(OptionLevel.IP, OptionName.IP_TTL, 37)
        @Expect(tcp.getSocketOptionIntNative(OptionLevel.IP, OptionName.IP_TTL) == 37)
        tcp.close()
    }

    @TestCase
    func case_so_error_after_failed_connect(): Unit {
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
        var readable = false
        try {
            @Expect(victim.getSocketOptionIntNative(OptionLevel.SOCKET, OptionName.SO_ERROR) == 0)
            readable = true
        } catch (e: Exception) {
            readable = false
        }
        @Expect(readable)
    }

    @TestCase
    func case_option_mutate_mid_block(): Unit {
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
                sleep(Duration.millisecond * 1200) // after 600ms mutated deadline, before 3s original
                conn.write(Array<UInt8>(10, repeat: 0x88))
                sleep(Duration.millisecond * 300)
                conn.close()
            } catch (e: Exception) {
                println("[case_option_mutate_mid_block] server: ${trunc("${e}", 50)}")
            } finally {
                server.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        let client = TcpSocket("127.0.0.1", UInt16(portRef.load()))
        client.connect(timeout: Some(Duration.second * 2))
        client.readTimeout = Some(Duration.second * 3)
        let m = spawn {
            sleep(Duration.millisecond * 300)
            var setOk = false
            try {
                client.readTimeout = Some(Duration.millisecond * 600)
                client.noDelay = true
                setOk = true
            } catch (e: Exception) {
                setOk = false
            }
            @Expect(setOk)
        }
        var n: Int64 = -1
        try {
            n = client.read(Array<UInt8>(64, repeat: 0))
        } catch (e: Exception) {
            println("[case_option_mutate_mid_block] read: ${trunc("${e}", 50)}")
        }
        @Expect(n == 10)
        m.get()
        client.close()
        done.waitUntilZero()
        serverTask.get()
    }

    @TestCase
    func case_buffersize_os_readback(): Unit {
        let t = TcpSocket("127.0.0.1", 1)
        t.receiveBufferSize = 16384
        t.sendBufferSize = 32768
        @Expect(t.receiveBufferSize == 16384)
        @Expect(t.sendBufferSize == 32768)
        @Expect(t.getSocketOptionIntNative(OptionLevel.SOCKET, OptionName.SO_RCVBUF) == 16384)
        @Expect(t.getSocketOptionIntNative(OptionLevel.SOCKET, OptionName.SO_SNDBUF) == 32768)
        t.close()

        let u = UdpSocket(bindAt: 0)
        u.bind()
        u.receiveBufferSize = 16384
        @Expect(u.receiveBufferSize == 16384)
        @Expect(u.getSocketOptionIntNative(OptionLevel.SOCKET, OptionName.SO_RCVBUF) == 16384)
        u.close()
    }
}
