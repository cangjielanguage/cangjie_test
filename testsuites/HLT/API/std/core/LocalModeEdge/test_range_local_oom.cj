/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %local %cmp_opt --experimental --enable-local-mode %f -o %output --mock=off %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args 

import std.unittest.*
import std.unittest.testmacro.*

@Test
class TestRangeLocalOom {
    @TestCase
    func localRangeLiteralHashCodeEqual(): Unit {
        let r1: Range<Int64> @local! = 1..5
        let r2: Range<Int64> @local! = 1..5
        let h1 = r1.hashCode()
        let h2 = r2.hashCode()
        @Expect(h1 == h2, true)
    }

    @TestCase
    func localArrayBearerPathOk(): Unit {
        let ranges: Array<Range<Int64>> @local! = [1..5, 1..5]
        let r1: Range<Int64> @local? = ranges[0]
        let r2: Range<Int64> @local? = ranges[1]
        @Expect(r1.hashCode() == r2.hashCode(), true)
    }
}
