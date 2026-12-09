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
public class Test_IPv6ZonePredicate {

    @TestCase
    func case_zone_predicates(): Unit {
        let zl = IPAddress.parse("::1%1")
        let zz = IPAddress.parse("::%1")
        @Expect(zl.isLoopback())
        @Expect(zz.isUnspecified())
        @Expect(!zl.isGlobalUnicast())
    }

    @TestCase
    func case_controls(): Unit {
        @Expect(IPAddress.parse("::1").isLoopback())
        @Expect(IPAddress.parse("::").isUnspecified())
        @Expect(!IPAddress.parse("::1").isGlobalUnicast())
        @Expect(IPAddress.parse("ff02::1%1").isMulticast())
        @Expect(IPAddress.parse("ff02::1").isMulticast())
    }
}
