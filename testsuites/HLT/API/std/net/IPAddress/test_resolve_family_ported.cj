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
public class Test_ResolveFamilyPorted {

    @TestCase
    func case_family_filter_literals(): Unit {
        @Expect(IPAddress.resolve(AddressFamily.INET6, "127.0.0.1").size == 0)
        @Expect(IPAddress.resolve(AddressFamily.INET, "::1").size == 0)
    }

    @TestCase
    func case_family_filter_hostname_control(): Unit {
        let v6only = IPAddress.resolve(AddressFamily.INET6, "localhost")
        @Expect(v6only.size > 0)
        for (a in v6only) {
            @Expect(a.isIPv6())
        }
        let lit = IPAddress.resolve("127.0.0.1")
        @Expect(lit.size == 1)
        @Expect(lit[0] == IPAddress.parse("127.0.0.1"))
    }

    @TestCase
    func case_resolve_nxdomain_empty(): Unit {
        @Expect(IPAddress.resolve("does-not-exist.invalid").size == 0)
    }

    @TestCase
    func case_resolve_legacy_consistency(): Unit {
        for (s in ["127.1", "1.2", "2130706433", "0x7f.0.0.1", "0177.0.0.1",
            "127.0.0.1."]) {
            @Expect(IPAddress.tryParse(s).isNone())
            @Expect(IPAddress.resolve(s).size == 0)
        }
        let dual = IPAddress.resolve("localhost")
        @Expect(dual.size >= 1)
        for (a in dual) {
            @Expect(a.isIPv4() || a.isIPv6())
        }
        @Expect(IPAddress.resolve("::ffff:127.0.0.1").size == 1)
        @Expect(IPAddress.resolve("fe80::1%1").size == 1)
    }
}
