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
public class Test_UdpJdkPorted {

    @TestCase
    func case_connect_port_zero_os_faithful(): Unit {
        let u = UdpSocket(bindAt: 0u16)
        u.bind()
        u.connect(IPSocketAddress(IPv4Address.parse("127.0.0.1"), 0))
        let ra = u.remoteAddress
        @Expect(ra.isSome())
        let ras = (ra.getOrThrow() as IPSocketAddress).getOrThrow()
        @Expect(ras.address.toString() == "127.0.0.1")
        @Expect(ras.port == 0)
        let peer = UdpSocket(bindAt: 0u16)
        peer.bind()
        peer.receiveTimeout = Some(Duration.second * 2)
        u.sendTo(IPSocketAddress(IPv4Address.parse("127.0.0.1"), saPort(peer.localAddress)), [7u8])
        let (_, n) = peer.receiveFrom(Array<Byte>(8, repeat: 0u8))
        @Expect(n == 1)
        var wildcardRejected = false
        try {
            u.connect(IPSocketAddress(IPv4Address.parse("0.0.0.0"), 0))
        } catch (e: Exception) {
            wildcardRejected = true
        }
        @Expect(wildcardRejected)
        u.close()
        peer.close()
    }

    @TestCase
    func case_sendto_port_zero_os_faithful(): Unit {
        let u = UdpSocket(bindAt: 0u16)
        u.bind()
        u.sendTo(IPSocketAddress(IPv4Address.parse("127.0.0.1"), 0), [1u8, 2u8])
        u.close()
    }

    @TestCase
    func case_explicit_bind_required(): Unit {        let u = UdpSocket(bindAt: 0u16)  // bind() deliberately not called
        var sendThrew = false
        var sendMsg = ""
        try {
            u.sendTo(IPSocketAddress(IPv4Address.parse("127.0.0.1"), 9), [1u8])
        } catch (e: SocketException) {
            sendThrew = true
            sendMsg = e.message
        }
        @Expect(sendThrew)
        @Expect(sendMsg.contains("not bound"))
        var recvThrew = false
        try {
            u.receiveTimeout = Some(Duration.millisecond * 300)
            let _ = u.receiveFrom(Array<Byte>(16, repeat: 0u8))
        } catch (e: SocketException) {
            recvThrew = true
        } catch (e: SocketTimeoutException) {
        }
        @Expect(recvThrew)
        u.close()
    }

    @TestCase
    func case_localep_wildcard_unchanged(): Unit {
        let peer = UdpSocket(bindAt: 0u16)
        peer.bind()
        peer.receiveTimeout = Some(Duration.second * 2)
        let u = UdpSocket(bindAt: 0u16)
        u.bind()
        let before = (u.localAddress as IPSocketAddress).getOrThrow()
        @Expect(before.address.toString() == "0.0.0.0")
        u.sendTo(IPSocketAddress(IPv4Address.parse("127.0.0.1"), saPort(peer.localAddress)), [1u8, 2u8])
        let (_, n) = peer.receiveFrom(Array<Byte>(8, repeat: 0u8))
        @Expect(n == 2)
        let after = (u.localAddress as IPSocketAddress).getOrThrow()
        @Expect(after.address.toString() == "0.0.0.0")
        @Expect(after.port == before.port)
        u.close()
        peer.close()
    }
}
