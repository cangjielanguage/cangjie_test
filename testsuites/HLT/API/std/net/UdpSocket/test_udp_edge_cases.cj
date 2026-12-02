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

// Adversarial UDP edge probes; RED PIN anchors issue 07.
@Test
public class Test_UDPEdgeCases {

    // Probe 11: UdpSocket disconnect without prior connect.
    @TestCase
    func case_udp_disconnect_without_connect(): Unit {
        let sock = UdpSocket(bindAt: 0)
        sock.bind()
        var threw = false
        try {
            sock.disconnect()
        } catch (e: Exception) {
            threw = true
        }
        @Expect(!threw)
        @Expect(sock.remoteAddress.isNone())
        sock.close()
    }

    // Probe 12: RED PIN (issue 07): a second connect() must change the peer
    // per POSIX; currently throws "Socket is already connected". The data
    // path is verified end to end either way (disconnect fallback).
    @TestCase
    func case_udp_reconnect(): Unit {
        let portA = AtomicInt64(0)
        let portB = AtomicInt64(0)
        let ready = SyncCounter(2)
        let done = SyncCounter(2)
        let gotAtA = AtomicInt64(-1)
        let gotAtB = AtomicInt64(-1)
        let taskA = spawn {
            let s = UdpSocket(bindAt: 0)
            try {
                s.bind()
                portA.store(Int64(saPort(s.localAddress)))
                ready.dec()
                let buf = Array<Byte>(8, repeat: 0)
                let (_, n) = s.receiveFrom(buf)
                gotAtA.store(n)
            } finally {
                s.close()
            }
            done.dec()
        }
        let taskB = spawn {
            let s = UdpSocket(bindAt: 0)
            try {
                s.bind()
                portB.store(Int64(saPort(s.localAddress)))
                ready.dec()
                let buf = Array<Byte>(8, repeat: 0)
                let (_, n) = s.receiveFrom(buf)
                gotAtB.store(n)
            } finally {
                s.close()
            }
            done.dec()
        }
        ready.waitUntilZero()

        let client = UdpSocket(bindAt: 0)
        client.bind()
        client.connect(IPSocketAddress("127.0.0.1", UInt16(portA.load())))
        client.send("first".toArray())
        var reconnectThrows = false
        try {
            client.connect(IPSocketAddress("127.0.0.1", UInt16(portB.load())))
        } catch (e: SocketException) {
            reconnectThrows = true
        }
        @Expect(!reconnectThrows)
        if (reconnectThrows) {
            client.disconnect()
            client.connect(IPSocketAddress("127.0.0.1", UInt16(portB.load())))
        }
        client.send("second".toArray())
        done.waitUntilZero()
        taskA.get()
        taskB.get()
        @Expect(gotAtA.load() == 5)
        @Expect(gotAtB.load() == 6)
        client.close()
    }

    // Probe 14: TCP_NODELAY get on UDP socket (level/name mismatch) should throw
    // SocketException (WSAENOPROTOOPT) rather than returning garbage.
    @TestCase
    func case_option_proto_mismatch(): Unit {
        let sock = UdpSocket(bindAt: 0)
        var caught = false
        try {
            let _ = sock.getSocketOptionIntNative(OptionLevel.TCP, OptionName.TCP_NODELAY)
        } catch (e: SocketException) {
            caught = true
        }
        @Expect(caught)
        sock.close()
    }

    @TestCase
    func case_after_disconnect_semantics(): Unit {
        try (peer = UdpSocket(bindAt: 0u16)) {
            peer.bind()
            let peerPort = saPort(peer.localAddress)
            try (u = UdpSocket(bindAt: 0u16)) {
                u.bind()
                u.receiveTimeout = Some(Duration.millisecond * 500)
                u.connect(IPSocketAddress("127.0.0.1", peerPort))
                peer.sendTo(IPSocketAddress("127.0.0.1", UInt16((u.localAddress as IPSocketAddress).getOrThrow().port)), "hi".toArray())
                let buf = Array<Byte>(16, repeat: 0u8)
                let n = u.receive(buf)
                @Expect(n == 2)
                u.disconnect()
                @Expect(u.remoteAddress.isNone())
                var recvThrew = false
                try {
                    let _ = u.receive(buf)
                } catch (e: SocketException) {
                    recvThrew = "${e}".contains("not connected")
                }
                @Expect(recvThrew)
                var sendThrew = false
                try {
                    u.send("x".toArray())
                } catch (e: SocketException) {
                    sendThrew = "${e}".contains("not connected")
                }
                @Expect(sendThrew)
                peer.sendTo(IPSocketAddress("127.0.0.1", UInt16((u.localAddress as IPSocketAddress).getOrThrow().port)), "hi2".toArray())
                let r = u.receiveFrom(buf)
                @Expect(r[1] == 3)
                @Expect(String.fromUtf8(buf[0..3]) == "hi2")
            }
        }
    }
}
