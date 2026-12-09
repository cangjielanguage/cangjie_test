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
public class Test_IPPrefixBoundary {

    @TestCase
    func case_v4_boundary_prefixes(): Unit {
        let zero = IPPrefix.parse("0.0.0.0/0")
        @Expect(zero.netmask().toString() == "0.0.0.0")
        @Expect(zero.hostmask().toString() == "255.255.255.255")
        @Expect(zero.broadcast().toString() == "255.255.255.255")
        @Expect(zero.contains(IPAddress.parse("1.2.3.4")))
        @Expect(!zero.contains(IPAddress.parse("::1")))

        let max32 = IPPrefix.parse("255.255.255.255/32")
        @Expect(max32.netmask().toString() == "255.255.255.255")
        @Expect(max32.network().toString() == "255.255.255.255")
        @Expect(max32.broadcast().toString() == "255.255.255.255")
        @Expect(max32.masked() == max32)
        @Expect(max32.contains(IPAddress.parse("255.255.255.255")))
        @Expect(!max32.contains(IPAddress.parse("255.255.255.254")))

        let p31 = IPPrefix.parse("192.168.1.0/31")
        @Expect(p31.netmask().toString() == "255.255.255.254")
        @Expect(p31.broadcast().toString() == "192.168.1.1")
        @Expect(p31.contains(IPAddress.parse("192.168.1.0")))
        @Expect(p31.contains(IPAddress.parse("192.168.1.1")))
        @Expect(!p31.contains(IPAddress.parse("192.168.1.2")))
    }

    @TestCase
    func case_v6_boundary_prefixes(): Unit {
        let v6128 = IPPrefix.parse("2001:db8::/128")
        @Expect(v6128.netmask().toString() == "ffff:ffff:ffff:ffff:ffff:ffff:ffff:ffff")
        @Expect(v6128.broadcast().toString() == "2001:db8::")
        @Expect(v6128.contains(IPAddress.parse("2001:db8::")))
        @Expect(!v6128.contains(IPAddress.parse("2001:db8::1")))

        let v60 = IPPrefix.parse("::/0")
        @Expect(v60.netmask().toString() == "::")
        @Expect(v60.hostmask().toString() == "ffff:ffff:ffff:ffff:ffff:ffff:ffff:ffff")
        @Expect(v60.contains(IPAddress.parse("2001:db8::1")))
        @Expect(!v60.contains(IPAddress.parse("1.2.3.4")))
    }
}
