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
class Test_TC_LMAPI_ARRAY_PRED {
    // all quantifies over every slot of the shared array
    @TestCase
    func allQuantifier(): Unit {
        let v: Array<Int64> @local? = [1, 2, 3]
        @Expect(v.all({x => x > 0}), true)
        @Expect(v.all({x => x < 3}), false)
    }

    // all over an empty array is vacuously true
    @TestCase
    func emptyArrayAllVacuous(): Unit {
        let empty: Array<Int64> @local? = []
        @Expect(empty.all({_ => false}), true)
    }

    // any and none split the predicate space on the shared array
    @TestCase
    func anyNoneQuantifiers(): Unit {
        let v: Array<Int64> @local? = [1, 2, 3]
        @Expect(v.any({x => x == 2}))
        @Expect(v.any({x => x > 10}), false)
        @Expect(v.none({x => x < 0}), true)
        @Expect(v.none({x => x > 1}), false)
    }

    // fold on the exclusive array collapses the slots into one value
    @TestCase
    func foldOnExclusive(): Unit {
        let f: Array<Int64> @local! = Array<Int64>(3, {i => i}) @local!
        let folded = f.fold(0, {acc, x => acc + x})
        @Expect(folded, 3)
    }
}
