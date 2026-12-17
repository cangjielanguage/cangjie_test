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

func contentsEqual(actual: Array<Int64> @local?, expected: Array<Int64>): Bool {
    if (actual.size != expected.size) { return false }
    for (i in 0..expected.size) {
        if (actual[i] != expected[i]) { return false }
    }
    return true
}

@Test
class Test_h01_array_map_chain {
    // h01: a map/filter/fold chain over a local array keeps every stage and
    // the source array inside one stable local region
    @TestCase
    func mapFilterFoldChain(): Unit {
        let source: Array<Int64> @local! = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
        let mapped: Array<Int64> @local! = source.map({value => value * value})
        let filtered: Array<Int64> @local! = mapped.filter({value => value % 2 == 0})
        let result: Int64 @local! = filtered.fold(0, {sum, value => sum + value})
        @Expect(contentsEqual(mapped, [1, 4, 9, 16, 25, 36, 49, 64, 81, 100]), true)
        @Expect(contentsEqual(filtered, [4, 16, 36, 64, 100]), true)
        @Expect(result == 220, true)
        @Expect(contentsEqual(source, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]), true)
    }
}
