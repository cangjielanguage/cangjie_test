/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt --experimental --enable-local-mode -o %output %f --mock=off %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args

import std.unittest.*
import std.unittest.common.*
import std.unittest.testmacro.*

@Test
class Test_TC_LMAPI_ARRAY_INIT {
    // empty literal-shaped init starts at size zero
    @TestCase
    func emptyArrayInit(): Unit {
        let empty: Array<Int64> @local! = Array<Int64>() @local!
        @Expect(empty.size, 0)
        @Expect(empty.isEmpty(), true)
    }

    // repeat fill and index-mapped init populate the slots
    @TestCase
    func filledAndMappedInit(): Unit {
        let filled: Array<Int64> @local! = Array<Int64>(3, repeat: 7) @local!
        @Expect(filled.size, 3)
        @Expect(filled[0], 7)
        @Expect(filled[2], 7)
        let mapped: Array<Int64> @local! = Array<Int64>(3, {index => index * 5}) @local!
        @Expect(mapped[1], 5)
    }

    // a shared-typed init produces a shared array over the mapped slots
    @TestCase
    func sharedLiteralInit(): Unit {
        let shared: Array<Int64> @local? = Array<Int64>(2, {index => index * 5}) @local?
        @Expect(shared.size, 2)
        @Expect(shared[1], 5)
    }

    // constraint: a negative fill count raises NegativeArraySizeException
    @TestCase
    func negativeSizeConstraint(): Unit {
        var e = @ExpectThrows[NegativeArraySizeException](Array<Int64>(-1, repeat: 0))
        @Expect(e?.message, Some(""))
    }
}
