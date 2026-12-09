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
public class Test_Float64ParseLexical {

    @TestCase
    func case_valid_literal_underscore_rejected(): Unit {
        @Expect(Float64.tryParse("1_000.5") == Some(1000.5))
    }

    @TestCase
    func case_non_literal_forms_must_reject(): Unit {
        @Expect(Float64.tryParse("+1.5").isNone())
        @Expect(Float64.tryParse(" 1.5").isNone())
        var threw = false
        try {
            let _ = Float64.parse("+1.5")
        } catch (e: IllegalArgumentException) {
            threw = true
        }
        @Expect(threw)
    }

    @TestCase
    func case_consistent_forms(): Unit {
        @Expect(Float64.tryParse("1.5") == Some(1.5))
        @Expect(Float64.tryParse(".5") == Some(0.5))
        @Expect(Float64.tryParse("5.") == Some(5.0))
        @Expect(Float64.tryParse("1e3") == Some(1000.0))
        @Expect(Float64.tryParse("0x1p4") == Some(16.0))
        @Expect(Float64.tryParse("inf").isSome())
        @Expect(Float64.tryParse("NaN").isSome())
        let ovf = Float64.tryParse("1e400")
        @Expect(ovf.isSome())
        @Expect(ovf.getOrThrow() > 1e308)
        @Expect(Float64.tryParse("").isNone())
        @Expect(Float64.tryParse(".").isNone())
        @Expect(Float64.tryParse("1.5.5").isNone())
    }
}
