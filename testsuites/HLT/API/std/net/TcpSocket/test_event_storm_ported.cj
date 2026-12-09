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

func csum(b: Array<Byte>, n: Int64): Int64 {
    var s: Int64 = 0
    for (i in 0..n) { s += Int64(b[i]) }
    return s % 65536
}

func fill(b: Array<Byte>, ph: Int64): Unit {
    for (i in 0..b.size) { b[i] = Byte((i * 11 + ph * 29 + 0x3C) % 256) }
}

func storm(rounds: Int64): Unit {
    for (i in 0..rounds) {
        let t = TcpSocket("127.0.0.1", 1)
        t.close()
        let u = UdpSocket(bindAt: 0u16)
        u.bind()
        u.close()
        let s2 = TcpServerSocket(bindAt: 0)
        s2.bind()
        let f = TcpServerSocket(bindAt: saPort(s2.localAddress)) // double-bind silent success (issue-16 shape)
        try { f.bind() } catch (e: Exception) { }
        f.close()
        s2.close()
        let w = UdpSocket(bindAt: 0u16)
        w.bind()
        try { w.sendTo(IPSocketAddress(IPv4Address.parse("255.255.255.255"), 9), [1u8]) } catch (e: Exception) { }
        try { w.sendTo(IPSocketAddress(IPv4Address.parse("127.0.0.1"), 9), Array<Byte>(65508, repeat: 0u8)) } catch (e: Exception) { }
        w.connect(IPSocketAddress(IPv4Address.parse("127.0.0.1"), 9))
        try { w.connect(IPSocketAddress(IPv4Address.parse("127.0.0.1"), 9)) } catch (e: Exception) { }
        w.close()
        let _ = IPAddress.resolve("definitely-nxdomain-xyz28.invalid")
    }
}

@Test
public class Test_EventStormPorted {

    @TestCase
    func case_blocked_read_survives_storm(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let gotN = AtomicInt64(-1)
        let gotC = AtomicInt64(-1)
        let st = spawn {
            let server = TcpServerSocket(bindAt: 0)
            try {
                server.bind()
                portRef.store(Int64(saPort(server.localAddress)))
                ready.dec()
                let conn = server.accept(timeout: Some(Duration.second * 8))
                sleep(Duration.millisecond * 3000)
                let buf = Array<Byte>(1024, repeat: 0u8)
                fill(buf, 5)
                conn.write(buf)
                conn.close()
            } catch (e: Exception) {
                println("[storm-srv] ${trunc("${e}", 60)}")
            } finally {
                done.dec()
            }
        }
        ready.waitUntilZero()
        let a = TcpSocket("127.0.0.1", UInt16(portRef.load()))
        a.connect(timeout: Some(Duration.second * 2))
        a.readTimeout = Some(Duration.second * 8)
        let rd = spawn {
            try {
                let buf = Array<Byte>(1024, repeat: 0u8)
                let n = a.read(buf)
                gotN.store(Int64(n))
                gotC.store(csum(buf, Int64(n)))
            } catch (e: Exception) {
                println("[storm-rd] ${trunc("${e}", 60)}")
                gotN.store(-2)
            }
        }
        let expectC = { =>
            let b = Array<Byte>(1024, repeat: 0u8)
            fill(b, 5)
            csum(b, 1024)
        }()
        storm(20) // tightened: HLT budget (~2.5s storm window < 3s peer write)
        rd.get()
        done.waitUntilZero()
        st.get()
        @Expect(gotN.load() == 1024)
        @Expect(gotC.load() == expectC)
        a.close()
    }

    @TestCase
    func case_blocked_accept_survives_storm(): Unit {
        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        let port = saPort(server.localAddress)
        let accepted = AtomicBool(false)
        let accDone = SyncCounter(1)
        let acc = spawn {
            try {
                let conn = server.accept(timeout: Some(Duration.second * 8))
                accepted.store(true)
                conn.close()
            } catch (e: Exception) {
                println("[storm-acc] ${trunc("${e}", 60)}")
            }
            accDone.dec()
        }
        let conn = spawn {
            sleep(Duration.millisecond * 2500)
            let c = TcpSocket("127.0.0.1", port)
            try { c.connect(timeout: Some(Duration.second * 2)) } catch (e: Exception) { println("[storm-conn] ${trunc("${e}", 60)}") }
        }
        storm(15) // ~1.8s window, connect arrives at 2.5s
        accDone.waitUntilZero()
        conn.get()
        @Expect(accepted.load())
        server.close()
    }
}
