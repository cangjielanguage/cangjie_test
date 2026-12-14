/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC-PIPE-0: %run %run_opt %output %run_utest_opt

@Test
class ArraySkipTest {
    // issue 1349: skip(0) on a slice (start != 0) must return a copy holding the
    // slice content at indices [0, len), not keep the stale start offset.
    @TestCase
    func testSkipZeroOnSliceReturnsSliceContent(): Unit {
        let base = [10, 20, 30, 40, 50, 60]
        let skipped = base[4..6].skip(0)
        @Expect(skipped.size, 2)
        @Expect(skipped[0], 50)
        @Expect(skipped[1], 60)
    }

    // out-of-bounds write scenario: writing through the skip(0) result of a slice
    // must stay inside the result's own backing storage.
    @TestCase
    func testSkipZeroOnSliceWriteIsolation(): Unit {
        let base = Array<Int64>(16, {i => i})
        let skipped = base[8..10].skip(0)
        skipped[0] = 0x7777
        skipped[1] = 0x8888
        @Expect(skipped[0], 0x7777)
        @Expect(skipped[1], 0x8888)
        @Expect(base[8], 8)
        @Expect(base[9], 9)
        @Expect(base[0], 0)
        @Expect(base[15], 15)
    }

    // reference-type elements exercise the GC write barrier through the skip(0)
    // result: on the unfixed build both the wild-reference read and the slot
    // store land outside the new backing array, so the defect shows up without
    // depending on which neighbor the out-of-bounds slot happens to hit.
    @TestCase
    func testSkipZeroOnSliceWithReferenceTypeElements(): Unit {
        let base = Array<Array<String>>(6, {i => ["v${i}"]})
        let skipped = base[4..6].skip(0)
        @Expect(skipped[0][0], "v4")
        @Expect(skipped[1][0], "v5")
        // slot reassignment stores only into the skip(0) result's own storage
        skipped[0] = ["changed"]
        @Expect(skipped[0][0], "changed")
        @Expect(base[4][0], "v4")
        @Expect(base[5][0], "v5")
    }

    // the result of skip(0) is an independent copy: neither aliasing direction.
    @TestCase
    func testSkipZeroOnSliceIsIndependentCopy(): Unit {
        let base = Array<Int64>(8, {i => i * 10})
        let skipped = base[3..6].skip(0)
        skipped[0] = -1
        base[4] = -2
        @Expect(skipped[0], -1)
        @Expect(skipped[1], 40)
        @Expect(base[3], 30)
        @Expect(base[4], -2)
    }

    @TestCase
    func testSkipZeroOnWholeArray(): Unit {
        let base = [1, 2, 3, 4, 5]
        let skipped = base.skip(0)
        @Expect(skipped.size, 5)
        @Expect(skipped[0], 1)
        @Expect(skipped[4], 5)
    }

    @TestCase
    func testSkipPositiveOnSlice(): Unit {
        let base = [10, 20, 30, 40, 50, 60]
        let skipped = base[2..6].skip(2)
        @Expect(skipped.size, 2)
        @Expect(skipped[0], 50)
        @Expect(skipped[1], 60)
    }

    @TestCase
    func testSkipBeyondSizeReturnsEmpty(): Unit {
        let base = [1, 2, 3]
        @Expect(base.skip(3).size, 0)
        @Expect(base[1..3].skip(5).size, 0)
    }

    @TestCase
    func testSkipZeroOnEmptyArrayAndEmptySlice(): Unit {
        let empty = Array<Int64>()
        @Expect(empty.skip(0).size, 0)
        let base = [1, 2, 3]
        @Expect(base[1..1].skip(0).size, 0)
    }

    @TestCase
    func testSkipZeroOnSliceOfSlice(): Unit {
        let base = [10, 20, 30, 40, 50, 60]
        let skipped = base[1..6][2..5].skip(0)
        @Expect(skipped.size, 3)
        @Expect(skipped[0], 40)
        @Expect(skipped[1], 50)
        @Expect(skipped[2], 60)
    }

    @TestCase
    func testSkipNegativeThrows(): Unit {
        var caught = false
        try {
            let _ = [1, 2, 3].skip(-1)
        } catch (e: IllegalArgumentException) {
            caught = true
        }
        @Expect(caught)
    }
}
