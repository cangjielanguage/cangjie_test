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
public class Test_IPPrefixLenLexical {

    @TestCase
    func case_leading_zeros_decimal(): Unit {
        @Expect(IPPrefix.tryParse("1.2.3.4/0").getOrThrow().prefixLength == 0)
        @Expect(IPPrefix.tryParse("1.2.3.4/00").getOrThrow().prefixLength == 0)
        @Expect(IPPrefix.tryParse("1.2.3.4/024").getOrThrow().prefixLength == 24)
        @Expect(IPPrefix.tryParse("1.2.3.4/000000000000000024").getOrThrow().prefixLength == 24)
        @Expect(IPPrefix.tryParse("cafe:cafe::/000000000000000064").getOrThrow().prefixLength == 64)
        @Expect(IPPrefix.tryParse("::/000000000000000128").getOrThrow().prefixLength == 128)
        @Expect(IPPrefix.tryParse("1.2.3.4/000000000000000024").getOrThrow().toString() == "1.2.3.4/24")
    }

    @TestCase
    func case_whole_consumption_rejected(): Unit {
        let bad = ["1.2.3.4/24 ", "1.2.3.4/ 24", "1.2.3.4/24x", "1.2.3.4/x24",
            "1.2.3.4/24.", "1.2.3.4/65536", "::/65536", "1.2.3.4/1e1"]
        for (s in bad) {
            @Expect(IPPrefix.tryParse(s).isNone())
        }
    }

    @TestCase
    func case_overflow_returns_none(): Unit {
        let overflow = ["1.2.3.4/123456789", "1.2.3.4/99999999999999999999",
            "1.2.3.4/0256", "1.2.3.4/256", "cafe:cafe::/256", "1.2.3.4/65536"]
        for (s in overflow) {
            @Expect(IPPrefix.tryParse(s).isNone())
        }
    }

    @TestCase
    func case_out_of_range_never_throws(): Unit {
        let outOfRange = ["1.2.3.4/255", "1.2.3.4/0256", "cafe:cafe::/0129",
            "cafe:cafe::/000000000000000129"]
        for (s in outOfRange) {
            var threw = false
            var none = false
            try {
                let r = IPPrefix.tryParse(s)
                none = r.isNone()
            } catch (e: Exception) {
                threw = true
            }
            @Expect(!threw)
            @Expect(none)
        }
    }
}
