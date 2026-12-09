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
public class Test_UdpResetSemantics {

    @TestCase
    func case_connected_udp_reset_then_datagram(): Unit {
        let doomed = UdpSocket(bindAt: 0u16)
        doomed.bind()
        let closedPort = saPort(doomed.localAddress)
        doomed.close()

        let v = UdpSocket(bindAt: 0u16)
        v.bind()
        v.connect(IPSocketAddress(IPv4Address.parse("127.0.0.1"), closedPort))
        v.receiveTimeout = Some(Duration.millisecond * 800)
        v.send(Array<UInt8>(10, repeat: 0x55)) // async error pending
        sleep(Duration.millisecond * 150)

        let occupant = UdpSocket(bindAt: closedPort)
        occupant.bind()
        sleep(Duration.millisecond * 100)
        occupant.sendTo(IPSocketAddress(IPv4Address.parse("127.0.0.1"), saPort(v.localAddress)), Array<UInt8>(10, repeat: 0x66))
        sleep(Duration.millisecond * 150)

        var reset = false
        try {
            let _ = v.receive(Array<UInt8>(64, repeat: 0))
        } catch (e: SocketException) {
            reset = true
        }
        @Expect(reset)
        var n: Int64 = -1
        try {
            n = v.receive(Array<UInt8>(64, repeat: 0))
        } catch (e: Exception) {
            println("[case_connected_udp_reset_then_datagram] recv2: ${trunc("${e}", 50)}")
        }
        @Expect(n == 10)
        v.close()
        occupant.close()
    }

    @TestCase
    func case_unconnected_udp_reset_then_datagram(): Unit {
        let doomed = UdpSocket(bindAt: 0u16)
        doomed.bind()
        let closedPort = saPort(doomed.localAddress)
        doomed.close()

        let u = UdpSocket(bindAt: 0u16)
        u.bind()
        let uAddr = IPSocketAddress(IPv4Address.parse("127.0.0.1"), saPort(u.localAddress))
        u.receiveTimeout = Some(Duration.millisecond * 800)

        u.sendTo(IPSocketAddress(IPv4Address.parse("127.0.0.1"), closedPort), Array<UInt8>(10, repeat: 0x55))
        sleep(Duration.millisecond * 150)
        let peer = UdpSocket(bindAt: 0u16)
        peer.bind()
        peer.sendTo(uAddr, Array<UInt8>(10, repeat: 0x66))
        sleep(Duration.millisecond * 150)

        var reset = false
        let buf = Array<UInt8>(64, repeat: 0)
        try {
            let _ = u.receiveFrom(buf)
        } catch (e: SocketException) {
            reset = true
        }
        @Expect(reset)
        var got = -1
        try {
            let (_, n) = u.receiveFrom(buf)
            got = n
            @Expect(buf[0] == 0x66)
        } catch (e: Exception) {
            println("[case_unconnected_udp_reset_then_datagram] recv2: ${trunc("${e}", 50)}")
        }
        @Expect(got == 10)
        u.close()
        peer.close()
    }
}
