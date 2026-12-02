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

func portR(addr: RawAddress): UInt16 {
    let b = addr.addr
    return UInt16(b[2]) * 256 + UInt16(b[3])
}

func makeV4(port: UInt16): RawAddress {
    let b = Array<Byte>(16, repeat: 0)
    b[0] = 2
    b[1] = 0
    b[2] = Byte(port >> 8)
    b[3] = Byte(port & 0xFF)
    b[4] = 127
    b[5] = 0
    b[6] = 0
    b[7] = 1
    return RawAddress(b)
}

const MSG_OOB: Int32 = 1
const MSG_PEEK: Int32 = 2

@Test
public class Test_RawSocketFlags {

    @TestCase
    func case_tcp_peek_not_consume(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverTask = spawn {
            let server = RawSocket(SocketDomain.IPV4, SocketType.STREAM, ProtocolType.TCP)
            try {
                server.bind(makeV4(0))
                portRef.store(Int64(portR(server.localAddress)))
                ready.dec()
                server.listen(5)
                let conn = server.accept(timeout: Some(Duration.second * 5))
                conn.send("hello".toArray(), 0)
                sleep(Duration.millisecond * 1500)
                conn.close()
            } finally {
                server.close()
            }
            done.dec()
        }
        ready.waitUntilZero()
        let client = RawSocket(SocketDomain.IPV4, SocketType.STREAM, ProtocolType.TCP)
        client.readTimeout = Some(Duration.second * 2)
        client.connect(makeV4(UInt16(portRef.load())), timeout: Some(Duration.second * 5))
        let buf = Array<Byte>(32, repeat: 0u8)
        @Expect(client.receive(buf, MSG_PEEK) == 5)
        @Expect(String.fromUtf8(buf[0..5]) == "hello")
        @Expect(client.receive(buf, 0) == 5)
        @Expect(String.fromUtf8(buf[0..5]) == "hello")
        @Expect(client.receive(buf, 0) == 0)
        client.close()
        done.waitUntilZero()
        serverTask.get()
    }

    @TestCase
    func case_tcp_oob(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverTask = spawn {
            let server = RawSocket(SocketDomain.IPV4, SocketType.STREAM, ProtocolType.TCP)
            try {
                server.bind(makeV4(0))
                portRef.store(Int64(portR(server.localAddress)))
                ready.dec()
                server.listen(5)
                let conn = server.accept(timeout: Some(Duration.second * 5))
                conn.send("ab".toArray(), 0)
                conn.send([0x55u8], MSG_OOB)
                sleep(Duration.millisecond * 1200)
                conn.close()
            } finally {
                server.close()
            }
            done.dec()
        }
        ready.waitUntilZero()
        let client = RawSocket(SocketDomain.IPV4, SocketType.STREAM, ProtocolType.TCP)
        client.readTimeout = Some(Duration.second * 2)
        client.connect(makeV4(UInt16(portRef.load())), timeout: Some(Duration.second * 5))
        let buf = Array<Byte>(32, repeat: 0u8)
        @Expect(client.receive(buf, MSG_OOB) == 1)
        @Expect(buf[0] == 0x55)
        let n = client.receive(buf, 0)
        @Expect(n == 2)
        @Expect(String.fromUtf8(buf[0..n]) == "ab")
        client.close()
        done.waitUntilZero()
        serverTask.get()
    }

    @TestCase
    func case_udp_peek_not_consume(): Unit {
        try (srv = UdpSocket(bindAt: 0u16)) {
            srv.bind()
            var rraw = RawSocket(SocketDomain.IPV4, SocketType.DATAGRAM, ProtocolType.UDP)
            rraw.bind(makeV4(0))
            let rp = portR(rraw.localAddress)
            try (snd = UdpSocket(bindAt: 0u16)) {
                snd.bind()
                snd.sendTo(IPSocketAddress("127.0.0.1", rp), "xyz".toArray())
            }
            rraw.readTimeout = Some(Duration.second * 2)
            let b = Array<Byte>(32, repeat: 0u8)
            @Expect(rraw.receiveFrom(b, MSG_PEEK)[1] == 3)
            @Expect(String.fromUtf8(b[0..3]) == "xyz")
            @Expect(rraw.receiveFrom(b, 0)[1] == 3)
            var drained = false
            try {
                let _ = rraw.receiveFrom(b, 0)
            } catch (e: SocketTimeoutException) {
                drained = true
            }
            @Expect(drained)
            rraw.close()
        }
    }

    @TestCase
    func case_invalid_combos_rejected(): Unit {
        var threw = false
        try {
            let s = RawSocket(SocketDomain.IPV4, SocketType.STREAM, ProtocolType.UDP)
            s.bind(makeV4(0))
            s.close()
        } catch (e: SocketException) {
            threw = true
        }
        @Expect(threw)
        var threw2 = false
        try {
            let s = RawSocket(SocketDomain.IPV4, SocketType.DATAGRAM, ProtocolType.TCP)
            s.bind(makeV4(0))
            s.close()
        } catch (e: SocketException) {
            threw2 = true
        }
        @Expect(threw2)
    }

    @TestCase
    func case_tcp_send_flags(): Unit {
        const MSG_OOB: Int32 = 1
        const MSG_DONTROUTE: Int32 = 4
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverTask = spawn {
            let server = RawSocket(SocketDomain.IPV4, SocketType.STREAM, ProtocolType.TCP)
            try {
                server.bind(makeV4(0))
                portRef.store(Int64(portR(server.localAddress)))
                ready.dec()
                server.listen(5)
                let conn = server.accept(timeout: Some(Duration.second * 5))
                let buf = Array<Byte>(32, repeat: 0u8)
                conn.readTimeout = Some(Duration.second * 2)
                @Expect(conn.receive(buf, 0) == 6)
                @Expect(String.fromUtf8(buf[0..6]) == "inband")
                @Expect(conn.receive(buf, MSG_OOB) == 1)
                @Expect(buf[0] == 0x55)
                conn.close()
            } finally {
                server.close()
            }
            done.dec()
        }
        ready.waitUntilZero()
        let client = RawSocket(SocketDomain.IPV4, SocketType.STREAM, ProtocolType.TCP)
        client.connect(makeV4(UInt16(portRef.load())), timeout: Some(Duration.second * 5))
        client.send("inband".toArray(), MSG_DONTROUTE)
        client.send([0x55u8], MSG_OOB)
        client.close()
        done.waitUntilZero()
        serverTask.get()
    }

    @TestCase
    func case_udp_send_flags(): Unit {
        const MSG_DONTROUTE: Int32 = 4
        try (srv = UdpSocket(bindAt: 0u16)) {
            srv.bind()
            let sp = saPort(srv.localAddress)
            var raw = RawSocket(SocketDomain.IPV4, SocketType.DATAGRAM, ProtocolType.UDP)
            raw.bind(makeV4(0))
            let rp = portR(raw.localAddress)
            raw.sendTo(makeV4(sp), "flagged".toArray(), MSG_DONTROUTE)
            srv.receiveTimeout = Some(Duration.second * 2)
            let buf = Array<Byte>(32, repeat: 0u8)
            let (_, n) = srv.receiveFrom(buf)
            @Expect(n == 7)
            @Expect(String.fromUtf8(buf[0..n]) == "flagged")
            raw.close()
        }
    }

    @TestCase
    func case_listen_twice_noop(): Unit {
        let raw = RawSocket(SocketDomain.IPV4, SocketType.STREAM, ProtocolType.TCP)
        raw.bind(makeV4(0))
        let rp = portR(raw.localAddress)
        raw.listen(5)
        var againThrew = false
        try {
            raw.listen(5)
        } catch (e: Exception) {
            againThrew = true
        }
        @Expect(!againThrew)
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let clientTask = spawn {
            let cli = RawSocket(SocketDomain.IPV4, SocketType.STREAM, ProtocolType.TCP)
            try {
                ready.waitUntilZero()
                cli.connect(makeV4(rp), timeout: Some(Duration.second * 2))
                cli.send([9u8], 0)
            } finally {
                cli.close()
                done.dec()
            }
        }
        portRef.store(1)
        ready.dec()
        let conn = raw.accept(timeout: Some(Duration.second * 2))
        let buf = Array<Byte>(8, repeat: 0u8)
        let n = conn.receive(buf, 0)
        @Expect(n == 1)
        @Expect(buf[0] == 9u8)
        conn.close()
        clientTask.get()
        raw.close()
    }

    @TestCase
    func case_domain_type_protocol_matrix(): Unit {
        let doms = [SocketDomain.IPV4, SocketDomain.IPV6]
        for (d in doms) {
            for (legal in [(SocketType.STREAM, ProtocolType.TCP), (SocketType.DATAGRAM, ProtocolType.UDP)]) {
                let r = RawSocket(d, legal[0], legal[1])
                r.close()
            }
            for (cross in [(SocketType.STREAM, ProtocolType.UDP), (SocketType.DATAGRAM, ProtocolType.TCP)]) {
                var ok = false
                try {
                    let r = RawSocket(d, cross[0], cross[1])
                    r.close()
                    ok = true
                } catch (e: SocketException) {
                    @Expect("${e}".contains("10043"))
                }
                @Expect(!ok)
            }
            for (rawc in [(SocketType.RAW, ProtocolType.RAW), (SocketType.RAW, ProtocolType.TCP)]) {
                var ok = false
                try {
                    let r = RawSocket(d, rawc[0], rawc[1])
                    r.close()
                    ok = true
                } catch (e: SocketException) {
                    @Expect("${e}".contains("10013"))
                }
                @Expect(!ok)
            }
            var ok = false
            try {
                let r = RawSocket(d, SocketType.SEQPACKET, ProtocolType.TCP)
                r.close()
                ok = true
            } catch (e: SocketException) {
                @Expect("${e}".contains("10044"))
            }
            @Expect(!ok)
        }
    }
}
