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
public class Test_Float16ParseLexical {

    @TestCase
    func case_float16_valid_literal_rejected(): Unit {
        @Expect(Float16.tryParse("1_000.5").isSome())
    }

    @TestCase
    func case_float16_non_literal_must_reject(): Unit {
        @Expect(Float16.tryParse("+1.5").isNone())
        @Expect(Float16.tryParse(" 1.5").isNone())
    }
}
