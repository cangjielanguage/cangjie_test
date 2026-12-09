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
import std.time.*
import std.unittest.*
import std.unittest.testmacro.*

func saPort(sa: SocketAddress): UInt16 {
    return (sa as IPSocketAddress).getOrThrow().port
}

@When[os == "Windows"]
@Test
public class Test_ErrnoTaxonomy {

    @TestCase
    func case_connect_refused_blocking_10061(): Unit {
        let doomed = TcpServerSocket(bindAt: 0)
        doomed.bind()
        let dport = saPort(doomed.localAddress)
        doomed.close()
        let victim = TcpSocket("127.0.0.1", dport)
        var msg = ""
        try {
            victim.connect()
        } catch (e: SocketException) {
            msg = "${e}"
        }
        @Expect(msg.contains("10061"))
        victim.close()
    }

    @TestCase
    func case_bind_addrnotavail_10049(): Unit {
        let bad = TcpServerSocket(bindAt: IPSocketAddress(IPv4Address.parse("203.0.113.1"), 0))
        var msg = ""
        try {
            bad.bind()
        } catch (e: SocketException) {
            msg = "${e}"
        }
        @Expect(msg.contains("10049"))
    }

    @TestCase
    func case_broadcast_wsaeacces_10013(): Unit {
        let u = UdpSocket(bindAt: 0u16)
        u.bind()
        var msg = ""
        try {
            u.sendTo(IPSocketAddress(IPv4Address.parse("255.255.255.255"), 9999), Array<UInt8>(10, repeat: 0x55))
        } catch (e: SocketException) {
            msg = "${e}"
        }
        @Expect(msg.contains("10013"))
        u.close()
    }

    @TestCase
    func case_blackhole_etimedout_10060(): Unit {
        let bh = TcpSocket("203.0.113.1", 9)
        var msg = ""
        try {
            bh.connect(timeout: Some(Duration.second * 30))
        } catch (e: SocketException) {
            msg = "${e}"
        } catch (e: SocketTimeoutException) {
            msg = "ST timeout ${e}"
        }
        @Expect(msg.contains("10060"))
        bh.close()
    }
}
