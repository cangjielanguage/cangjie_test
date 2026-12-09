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

func saPort(sa: SocketAddress): UInt16 {
    return (sa as IPSocketAddress).getOrThrow().port
}

@When[os == "Windows"]
@Test
public class Test_UdpSockoptPorted {

    @TestCase
    func case_dontroute_ttl_roundtrip(): Unit {
        let sock = UdpSocket(bindAt: 0u16)
        sock.bind()
        sock.setSocketOptionIntNative(OptionLevel.SOCKET, OptionName.SO_DONTROUTE, 1)
        @Expect(sock.getSocketOptionIntNative(OptionLevel.SOCKET, OptionName.SO_DONTROUTE) == 1)
        sock.setSocketOptionIntNative(OptionLevel.SOCKET, OptionName.SO_DONTROUTE, 0)
        @Expect(sock.getSocketOptionIntNative(OptionLevel.SOCKET, OptionName.SO_DONTROUTE) == 0)
        sock.setSocketOptionIntNative(OptionLevel.IP, OptionName.IP_TTL, 42)
        @Expect(sock.getSocketOptionIntNative(OptionLevel.IP, OptionName.IP_TTL) == 42)
        sock.close()
    }

    @TestCase
    func case_udp_buffer_tiny_verbatim(): Unit {
        let sock = UdpSocket(bindAt: 0u16)
        sock.bind()
        sock.receiveBufferSize = 2
        @Expect(sock.getSocketOptionIntNative(OptionLevel.SOCKET, OptionName.SO_RCVBUF) == 2)
        sock.sendBufferSize = 4
        @Expect(sock.getSocketOptionIntNative(OptionLevel.SOCKET, OptionName.SO_SNDBUF) == 4)
        sock.close()
    }

    @TestCase
    func case_udp_so_error_healthy(): Unit {
        let sock = UdpSocket(bindAt: 0u16)
        sock.bind()
        @Expect(sock.getSocketOptionIntNative(OptionLevel.SOCKET, OptionName.SO_ERROR) == 0)
        sock.close()
    }

    @TestCase
    func case_broadcast_family_mismatch(): Unit {
        let tcp = TcpSocket("127.0.0.1", 0)
        var threw = false
        try {
            tcp.setSocketOptionBool(OptionLevel.SOCKET, OptionName.SO_BROADCAST, true)
        } catch (e: SocketException) {
            threw = true
        }
        @Expect(threw)
        tcp.close()
        let udp = UdpSocket(bindAt: 0u16)
        udp.bind()
        udp.setSocketOptionBool(OptionLevel.SOCKET, OptionName.SO_BROADCAST, true)
        @Expect(udp.getSocketOptionBool(OptionLevel.SOCKET, OptionName.SO_BROADCAST))
        udp.close()
    }

    @TestCase
    func case_broadcast_send_delivery(): Unit {
        let recv = UdpSocket(bindAt: 0u16)
        recv.bind()
        let rport = (recv.localAddress as IPSocketAddress).getOrThrow().port
        recv.receiveTimeout = Some(Duration.millisecond * 800)
        let sender = UdpSocket(bindAt: 0u16)
        sender.bind()
        sender.setSocketOptionBool(OptionLevel.SOCKET, OptionName.SO_BROADCAST, true)
        var sent = false
        try {
            sender.sendTo(IPSocketAddress(IPv4Address.parse("255.255.255.255"), rport), Array<UInt8>(10, repeat: 0x77))
            sent = true
        } catch (e: Exception) {
            println("[case_broadcast_send_delivery] send: ${e}")
        }
        @Expect(sent)
        var got = -1
        let buf = Array<UInt8>(64, repeat: 0)
        try {
            let (_, n) = recv.receiveFrom(buf)
            got = n
            @Expect(buf[0] == 0x77)
        } catch (e: Exception) {
            println("[case_broadcast_send_delivery] recv: ${e}")
        }
        @Expect(got == 10)
        sender.close()
        recv.close()
    }

    @TestCase
    func case_v6_specific_bind_udp(): Unit {
        let u = UdpSocket(bindAt: IPSocketAddress(IPv6Address.parse("::1"), 0))
        u.bind()
        let la = (u.localAddress as IPSocketAddress).getOrThrow()
        @Expect(la.address.toString() == "::1")
        @Expect(la.port != 0)
        u.close()
    }

    @TestCase
    func case_rcvbuf_advisory_no_truncation(): Unit {
        let sender = UdpSocket(bindAt: 0u16)
        sender.bind()
        let recv = UdpSocket(bindAt: 0u16)
        recv.bind()
        recv.receiveBufferSize = 64
        @Expect(recv.receiveBufferSize == 64)
        sender.sendTo(IPSocketAddress(IPv4Address.parse("127.0.0.1"), saPort(recv.localAddress)), Array<Byte>(1024, repeat: 0xA5u8))
        recv.receiveTimeout = Some(Duration.second * 2)
        let (_, n) = recv.receiveFrom(Array<Byte>(2048, repeat: 0u8))
        @Expect(n == 1024)
        sender.close()
        recv.close()
    }
}
