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

func edgeRawV4(port: UInt16): RawAddress {
    let b = Array<Byte>(16, repeat: 0)
    b[0] = 2
    b[2] = Byte(port >> 8)
    b[3] = Byte(port & 0xFF)
    b[4] = 127
    b[7] = 1
    return RawAddress(b)
}

func edgeRawPort(addr: RawAddress): UInt16 {
    let bytes = addr.addr
    return UInt16(bytes[2]) * 256 + UInt16(bytes[3])
}

func edgeRefusedPort(): UInt16 {
    let s = TcpServerSocket(bindAt: 0)
    s.bind()
    let p = (s.localAddress as IPSocketAddress).getOrThrow().port
    s.close()
    return p
}

@Test
public class Test_RawEdgesPorted {

    @TestCase
    func case_raw_empty_buffer_returns_zero(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverTask = spawn {
            let server = RawSocket(SocketDomain.IPV4, SocketType.STREAM, ProtocolType.TCP)
            try {
                server.bind(edgeRawV4(0))
                server.listen(5)
                portRef.store(Int64(edgeRawPort(server.localAddress)))
                ready.dec()
                let conn = server.accept(timeout: Some(Duration.second * 3))
                conn.send([9u8, 9u8], 0)
                sleep(Duration.millisecond * 300)
                conn.close()
            } catch (e: Exception) {
                println("[eb-srv] ${trunc("${e}", 60)}")
            } finally {
                server.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        let c = RawSocket(SocketDomain.IPV4, SocketType.STREAM, ProtocolType.TCP)
        c.connect(edgeRawV4(UInt16(portRef.load())), timeout: Some(Duration.second * 2))
        sleep(Duration.millisecond * 200)
        var tcpZero = false
        try {
            tcpZero = c.receive(Array<Byte>(0, repeat: 0u8), 0) == 0
        } catch (e: Exception) {
            println("[eb-tcp] ${trunc(e.message, 60)}")
        }
        c.close()
        done.waitUntilZero()
        serverTask.get()

        let u = RawSocket(SocketDomain.IPV4, SocketType.DATAGRAM, ProtocolType.UDP)
        u.bind(edgeRawV4(0))
        var udpZero = false
        try {
            let (_, n) = u.receiveFrom(Array<Byte>(0, repeat: 0u8), 0)
            udpZero = n == 0
        } catch (e: Exception) {
            println("[eb-udp] ${trunc(e.message, 60)}")
        }
        u.close()
        @Expect(tcpZero)
        @Expect(udpZero)
    }

    @TestCase
    func case_raw_failed_connect_localaddr_observable(): Unit {
        let p = edgeRefusedPort()
        let c = RawSocket(SocketDomain.IPV4, SocketType.STREAM, ProtocolType.TCP)
        try {
            c.connect(edgeRawV4(p), timeout: Some(Duration.second * 2))
        } catch (e: Exception) {
        }
        var observable = false
        try {
            observable = edgeRawPort(c.localAddress) > 0
        } catch (e: Exception) {
            println("[eb-la] threw: ${trunc(e.message, 60)}")
        }
        c.close()
        @Expect(observable)
    }

    @TestCase
    func case_raw_connect_timeout_refused_unmasked(): Unit {
        let p = edgeRefusedPort()
        let c = RawSocket(SocketDomain.IPV4, SocketType.STREAM, ProtocolType.TCP)
        var refused = false
        try {
            c.connect(edgeRawV4(p), timeout: Some(Duration.second * 2))
        } catch (e: SocketException) {
            refused = e.message.contains("10061")
        } catch (e: SocketTimeoutException) {
            println("[eb-mask] masked: ${e.message}")
        }
        c.close()
        @Expect(refused)
    }

    @TestCase
    func case_raw_connect_blocking_refused_control(): Unit {
        let p = edgeRefusedPort()
        let c = RawSocket(SocketDomain.IPV4, SocketType.STREAM, ProtocolType.TCP)
        var refused = false
        try {
            c.connect(edgeRawV4(p))
        } catch (e: SocketException) {
            refused = e.message.contains("10061")
        }
        c.close()
        @Expect(refused)
    }
}
