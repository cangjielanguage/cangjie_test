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
public class Test_Int64ParseLexical {

    @TestCase
    func case_literal_forms_parse(): Unit {
        @Expect(Int64.tryParse("42") == Some(42))
        @Expect(Int64.tryParse("-42") == Some(-42))
        @Expect(Int64.tryParse("00042") == Some(42))
        @Expect(Int64.tryParse("0x10") == Some(16))
        @Expect(Int64.tryParse("0b101") == Some(5))
        @Expect(Int64.tryParse("0o17") == Some(15))
        @Expect(Int64.tryParse("1_000") == Some(1000))
        @Expect(Int64.tryParse("9223372036854775807") == Some(9223372036854775807))
        @Expect(Int64.tryParse("-9223372036854775808") == Some(-9223372036854775808))
    }

    @TestCase
    func case_non_literal_forms_rejected(): Unit {
        @Expect(Int64.tryParse("").isNone())
        @Expect(Int64.tryParse(" 42").isNone())
        @Expect(Int64.tryParse("42 ").isNone())
        @Expect(Int64.tryParse("1e3").isNone())
        @Expect(Int64.tryParse("1.5").isNone())
        @Expect(Int64.tryParse("１２").isNone())
        @Expect(Int64.tryParse("١٢٣").isNone())
        @Expect(Int64.tryParse("_100").isNone())
        @Expect(Int64.tryParse("100_").isNone())
        @Expect(Int64.tryParse("1__0").isNone())
    }

    @TestCase
    func case_overflow_rejected(): Unit {
        @Expect(Int64.tryParse("9223372036854775808").isNone())
        @Expect(Int64.tryParse("-9223372036854775809").isNone())
    }
}
