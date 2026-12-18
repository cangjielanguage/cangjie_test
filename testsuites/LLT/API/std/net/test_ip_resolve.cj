/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// EXEC: %compiler %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// EXEC: %run %run_opt %n.%suffix %run_utest_opt %run_args

import std.net.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
class Test {
    @TestCase
    func testQuirks(): Unit {
        // we should reject the leading zero in ip
        @Assert(IPAddress.resolve("00.0.0.0").size == 0)
        @Assert(IPAddress.resolve("0.01.0.0").size == 0)
        @Assert(IPAddress.resolve("0.0.010.0").size == 0)
        @Assert(IPAddress.resolve("0.0.0.00").size == 0)
    }

    @TestCase
    func testHexadecimalFormsBlocked(): Unit {
        // glibc inet_aton also parses hexadecimal ip forms, e.g. "0x7f000001"
        // is 127.0.0.1, so such strings must be rejected like other ip-like
        // domains (issue #1506). The rejection is done by the std gate and
        // holds on any platform, even where the resolver would not accept
        // these forms.
        @Assert(IPAddress.resolve("0x7f000001").size == 0)
        @Assert(IPAddress.resolve("0X7F000001").size == 0)
        @Assert(IPAddress.resolve("0xa9fea9fe").size == 0) // 169.254.169.254
        @Assert(IPAddress.resolve("0x0").size == 0)
        @Assert(IPAddress.resolve("0x7f.0.0.1").size == 0)
        @Assert(IPAddress.resolve("12.0x7f.0.1").size == 0)
        // same value, same fate: the decimal twin and the trailing-dot form
        // are rejected by the same gate (regression invariant for the
        // decimal/octal/hex dialect family)
        @Assert(IPAddress.resolve("2130706433").size == 0)
        @Assert(IPAddress.resolve("0x7f000001.").size == 0)
        // they are not ip literals either
        @Assert(IPAddress.tryParse("0x7f000001").isNone())
        // standard dotted decimal literal is still accepted
        @Assert(IPAddress.resolve("127.0.0.1").size == 1)
    }

    // Issue #1050: the requested family must also apply to literal addresses.
    @TestCase
    func testFamilyFiltersLiterals(): Unit {
        @Assert(IPAddress.resolve(AddressFamily.INET6, "127.0.0.1").size == 0)
        @Assert(IPAddress.resolve(AddressFamily.INET, "::1").size == 0)
        @Assert(IPAddress.resolve(AddressFamily.INET, "127.0.0.1").size == 1)
        @Assert(IPAddress.resolve(AddressFamily.INET6, "::1").size == 1)
        @Assert(IPAddress.resolve(AddressFamily.UNSPEC, "127.0.0.1").size == 1)
        @Assert(IPAddress.resolve(AddressFamily.UNSPEC, "::1").size == 1)
        // An IPv4-mapped literal is an IPv6 address, not an IPv4 one.
        @Assert(IPAddress.resolve(AddressFamily.INET6, "::ffff:127.0.0.1").size == 1)
        @Assert(IPAddress.resolve(AddressFamily.INET, "::ffff:127.0.0.1").size == 0)
    }
}
