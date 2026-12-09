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

@Test
public class Test_UdpMappedPorted {

    @TestCase
    func case_udp_mapped_connect(): Unit {
        var ok = false
        let u = UdpSocket(bindAt: 0)
        try {
            u.connect(IPSocketAddress.parse("[::ffff:127.0.0.1]:9"))
            ok = u.remoteAddress == Some(IPSocketAddress.parse("[::ffff:127.0.0.1]:9"))
        } catch (e: Exception) {
            println("[udp-mapped-connect] threw: ${e.message}")
        }
        u.close()
        @Expect(ok)
    }

    @TestCase
    func case_udp_mapped_bind(): Unit {
        var ok = false
        try {
            let u = UdpSocket(bindAt: IPSocketAddress.parse("[::ffff:127.0.0.1]:0"))
            u.bind()
            ok = true
            u.close()
        } catch (e: Exception) {
            println("[udp-mapped-bind] threw: ${e.message}")
        }
        @Expect(ok)
    }

    @TestCase
    func case_udp_v6_connect_control(): Unit {
        var ok = false
        let u = UdpSocket(bindAt: IPSocketAddress.parse("[::1]:0"))
        try {
            u.bind()
            u.connect(IPSocketAddress.parse("[::1]:9"))
            ok = u.remoteAddress == Some(IPSocketAddress.parse("[::1]:9"))
        } catch (e: Exception) {
            println("[udp-v6-control] threw: ${e.message}")
        }
        u.close()
        @Expect(ok)
    }

    @TestCase
    func case_udp_v4_socket_plain_v6_remote_divergence(): Unit {
        var threw = false
        var familyMsg = false
        let u = UdpSocket(bindAt: 0)
        try {
            u.connect(IPSocketAddress.parse("[::1]:9"))
        } catch (e: Exception) {
            threw = true
            familyMsg = e.message.contains("family")
        }
        u.close()
        @Expect(threw)
        @Expect(familyMsg)
    }

    @TestCase
    func case_udp_bind_port_65535(): Unit {
        var boundOk = false
        var addrOk = false
        let u = UdpSocket(bindAt: 65535)
        try {
            u.bind()
            boundOk = true
            addrOk = u.localAddress == IPSocketAddress.parse("0.0.0.0:65535")
        } catch (e: Exception) {
            println("[udp-65535] threw: ${e.message}")
        }
        u.close()
        @Expect(boundOk)
        @Expect(addrOk)
    }
}
