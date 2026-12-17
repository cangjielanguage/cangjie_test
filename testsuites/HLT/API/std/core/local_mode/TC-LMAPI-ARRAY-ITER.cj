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
class Test_TC_LMAPI_ARRAY_ITER {
    // the exclusive iterator drains every slot then reports exhaustion
    @TestCase
    func iteratorDrainsSlots(): Unit {
        let a: Array<Int64> @local! = Array<Int64>(3, {i => i * 2}) @local!
        let it: Iterator<Int64> @local! = a.iterator()
        var acc = 0
        for (_i in 0..3) {
            match (it.next()) {
                case Some(v) => acc += v
                case None => acc = -1000
            }
        }
        @Expect(acc, 6)
    }

    // the shared iterator steps through both elements then hits None
    @TestCase
    func sharedIteratorSteps(): Unit {
        let sh: Array<Int64> @local? = [10, 20]
        let it2: Iterator<Int64> @local? = sh.iterator()
        let hitFirst = match (it2.next()) { case Some(v) => v == 10; case None => false }
        @Expect(hitFirst, true)
        let hitSecond = match (it2.next()) { case Some(v) => v == 20; case None => false }
        @Expect(hitSecond, true)
        let exhausted = match (it2.next()) { case Some(_v) => false; case None => true }
        @Expect(exhausted, true)
    }
}
