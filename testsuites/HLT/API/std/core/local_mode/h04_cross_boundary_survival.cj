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

import std.runtime.*
import std.unittest.*
import std.unittest.common.*
import std.unittest.testmacro.*

// cross-mode construction: String(value: String @local?) produces a heap
// String copy, so a local value escaping its region through this constructor
// stays alive afterwards.
func makeEscapedString(): String {
    let localArray: Array<String> @local! = ["a", "bee", "c"]
    let localValue: String @local? = localArray[1]
    String(localValue)
}

@Test
class Test_h04_cross_boundary_survival {
    // h04: a String copied out of a local region through the cross-mode
    // constructor keeps its content while GC moves around the boundary
    @TestCase
    func escapedStringSurvival(): Unit {
        GC(heavy: true)
        let before = getGCCount()
        let escaped = makeEscapedString()
        let mid = getGCCount()
        let after = getGCCount()
        let freed = getGCFreedSize()
        @Expect(escaped, "bee")
        @Expect(mid >= before, true)
        @Expect(freed >= 0, true)
        @Expect(after - before <= 1, true)
    }
}
