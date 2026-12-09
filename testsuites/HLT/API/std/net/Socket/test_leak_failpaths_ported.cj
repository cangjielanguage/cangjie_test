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

func rawV4(port: UInt16): RawAddress {
    let b = Array<Byte>(16, repeat: 0)
    b[0] = 2
    b[2] = Byte(port >> 8)
    b[3] = Byte(port & 0xFF)
    b[4] = 127
    b[7] = 1
    return RawAddress(b)
}

@Test
public class Test_LeakFailPathsPorted {

    @TestCase
    func case_bind_fail_loop(): Unit {
        let v = TcpServerSocket(bindAt: 0)
        v.bind()
        let p = saPort(v.localAddress)
        var caught = 0
        let t0 = DateTime.now()
        for (i in 0..30) {
            let f = TcpServerSocket(bindAt: p)
            f.reuseAddress = false
            try {
                f.bind()
            } catch (e: SocketException) {
                caught += 1
            }
            f.close()
        }
        @Expect(caught == 30)
        @Expect(DateTime.now() - t0 < Duration.second * 10)
        v.close()
    }

    @TestCase
    func case_broadcast_reject_loop(): Unit {
        var caught = 0
        let t0 = DateTime.now()
        for (i in 0..30) {
            let u = UdpSocket(bindAt: 0u16)
            u.bind()
            try {
                u.sendTo(IPSocketAddress(IPv4Address.parse("255.255.255.255"), 9), [1u8])
            } catch (e: SocketException) {
                caught += 1
            }
            u.close()
        }
        @Expect(caught == 30)
        @Expect(DateTime.now() - t0 < Duration.second * 10)
    }

    @TestCase
    func case_oversize_reject_loop(): Unit {
        var caught = 0
        let t0 = DateTime.now()
        for (i in 0..30) {
            let u = UdpSocket(bindAt: 0u16)
            u.bind()
            try {
                u.sendTo(IPSocketAddress(IPv4Address.parse("127.0.0.1"), 9), Array<Byte>(65508, repeat: 0u8))
            } catch (e: Exception) {
                caught += 1
            }
            u.close()
        }
        @Expect(caught == 30)
        @Expect(DateTime.now() - t0 < Duration.second * 10)
    }

    @TestCase
    func case_raw_accept_before_listen_loop(): Unit {
        var caught = 0
        let t0 = DateTime.now()
        for (i in 0..30) {
            let s = RawSocket(SocketDomain.IPV4, SocketType.STREAM, ProtocolType.TCP)
            s.bind(rawV4(0))
            try {
                let _ = s.accept(timeout: Some(Duration.millisecond * 300))
            } catch (e: SocketException) {
                caught += 1
            }
            s.close()
        }
        @Expect(caught == 30)
        @Expect(DateTime.now() - t0 < Duration.second * 15)
    }

    @TestCase
    func case_udp_second_connect_reject_loop(): Unit {
        var caught = 0
        let t0 = DateTime.now()
        for (i in 0..30) {
            let u = UdpSocket(bindAt: 0u16)
            u.bind()
            u.connect(IPSocketAddress(IPv4Address.parse("127.0.0.1"), 9))
            try {
                u.connect(IPSocketAddress(IPv4Address.parse("127.0.0.1"), 9))
            } catch (e: SocketException) {
                caught += 1
            }
            u.close()
        }
        @Expect(caught == 30)
        @Expect(DateTime.now() - t0 < Duration.second * 10)
    }
}
