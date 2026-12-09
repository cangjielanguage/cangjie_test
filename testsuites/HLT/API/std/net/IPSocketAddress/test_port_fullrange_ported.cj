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

@Test
public class Test_PortFullRangePorted {

    @TestCase
    func case_v4_port_domain_roundtrip(): Unit {
        var bad = 0
        var first = ""
        for (p in 0..65535) {
            let s = "127.0.0.1:${p}"
            let a = IPSocketAddress.parse(s)
            if (a.port != UInt16(p)) {
                bad += 1
                if (first == "") { first = "port-mismatch ${s} -> ${a.port}" }
            }
            let a2 = IPSocketAddress.parse(a.toString())
            if (a2 != a) {
                bad += 1
                if (first == "") { first = "roundtrip-mismatch ${s} -> ${a.toString()}" }
            }
            let a3 = IPSocketAddress(IPv4Address.parse("127.0.0.1"), UInt16(p))
            if (a3 != a || a3.hashCode() != a.hashCode()) {
                bad += 1
                if (first == "") { first = "ctor-equality-mismatch ${s}" }
            }
        }
        @Expect(bad == 0)
        if (bad != 0) {
            println("[port-domain] first violation: ${first}")
        }
    }

    @TestCase
    func case_v6_zone_port_domain_roundtrip(): Unit {
        var bad = 0
        for (p in 0..65535) {
            let a = IPSocketAddress.parse("[::1%1]:${p}")
            if (a.port != UInt16(p)) { bad += 1 }
            let a2 = IPSocketAddress.parse(a.toString())
            if (a2 != a) { bad += 1 }
        }
        @Expect(bad == 0)
    }
}
