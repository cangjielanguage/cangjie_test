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

import std.convert.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class Test_Int64Radix {

    @TestCase
    func case_radix_bounds(): Unit {
        @Expect(Int64.parse("101", radix: 2) == 5)
        @Expect(Int64.parse("z", radix: 36) == 35)
        @Expect(Int64.tryParse("101", radix: 1).isNone())
        @Expect(Int64.tryParse("1", radix: 37).isNone())
        var threw = false
        try {
            let _ = Int64.parse("101", radix: 1)
        } catch (e: IllegalArgumentException) {
            threw = true
        }
        @Expect(threw)
    }

    @TestCase
    func case_negative_with_radix(): Unit {
        @Expect(Int64.parse("-ff", radix: 16) == -255)
        @Expect(Int64.tryParse("-777", radix: 8) == Some(-511))
    }

    @TestCase
    func case_format_parse_roundtrip(): Unit {
        let values: Array<Int64> = [-1, 0, 1, 42, 255, 9223372036854775807, -9223372036854775808]
        for (v in values) {
            @Expect(Int64.parse(v.format("b"), radix: 2) == v)
            @Expect(Int64.parse(v.format("o"), radix: 8) == v)
            @Expect(Int64.parse("${v}", radix: 10) == v)
            @Expect(Int64.parse(v.format("x"), radix: 16) == v)
        }
        @Expect(255.format("b") == "11111111")
        @Expect(255.format("o") == "377")
        @Expect(255.format("x") == "ff")
        @Expect(255.format("#x") == "0xff")
    }
}
