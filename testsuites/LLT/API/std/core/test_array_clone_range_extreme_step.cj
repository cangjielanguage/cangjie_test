/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// EXEC: %run %run_opt %output %run_utest_opt

import std.unittest.*
import std.unittest.testmacro.*

/*
 * Regression test for the Array.clone(range) underlying-array bug
 * (issue 1495, AUDIT Case 08 finding 2).
 *
 * Array.clone(range) computed the element count with the inline expression
 * `(end_ - start_ + step + offset) / step`, which wraps around under
 * @OverflowWrapping for extreme steps (e.g. Int64.Min) and yields a wrong
 * size (0 instead of 1 for `2..=0 : Int64.Min`). The dedicated
 * `rangeCloneSize` helper (already used by the local-mode overload)
 * computes the count without that wrap-around and is now used here too.
 *
 * Note: the Array.skip(0) finding (issue 1349) is tracked and fixed by a
 * separate PR and is deliberately not covered here to avoid overlapping
 * changes.
 */

@Test
class ArrayCloneRangeExtremeStepTest {
    @TestCase
    func testCloneRangeExtremeStep(): Unit {
        let arr = [10, 20, 30]
        // The extreme-step range that wrapped to size 0 before the fix.
        let extreme = arr.clone(2..=0 : Int64.Min)
        @Expect(extreme.size, 1)
        @Expect(extreme[0], 30)
        // Conventional ranges behave exactly as before.
        let asc = arr.clone(0..2)
        @Expect(asc.size, 2)
        @Expect(asc[0], 10)
        @Expect(asc[1], 20)
        let closed = arr.clone(0..=2)
        @Expect(closed.size, 3)
        @Expect(closed[2], 30)
        let desc = arr.clone(2..=0 : -1)
        @Expect(desc.size, 3)
        @Expect(desc[0], 30)
        @Expect(desc[2], 10)
        let stepped = arr.clone(0..=2 : 2)
        @Expect(stepped.size, 2)
        @Expect(stepped[1], 30)
    }
}
