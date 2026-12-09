/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args 

import std.unittest.*
import std.unittest.testmacro.*

func arrStr(a: Array<Int64>): String {
    return a.fold("", { acc, v => acc + "${v}," })
}

func getAt(a: Array<Int64>, i: Int64): Option<Int64> {
    return a.get(i)
}

@Test
class TestArraySliceCopyTo {

    @TestCase
    func sliceSharesBuffer(): Unit {
        let src = [1, 2, 3, 4, 5]
        let s = src.slice(0, 3)
        s[1] = 77
        @Expect(src[1], 77)
    }

    @TestCase
    func cloneRangeIsDeep(): Unit {
        let src = [1, 2, 3, 4, 5]
        let c = src.clone(0..3)
        c[0] = 99
        @Expect(src[0], 1)
        @Expect(c[0], 99)
        @Expect(src.clone(1..4), [2, 3, 4])
        @Expect(src.clone(2..2).size, 0)
        @Expect(src.clone(0..5), [1, 2, 3, 4, 5])
    }

    @TestCase
    func sliceLenSemantics(): Unit {
        @Expect([1, 2, 3, 4].slice(1, 2), [2, 3])
        @Expect([1, 2, 3].slice(1, 0).size, 0)
        @Expect([1, 2, 3].slice(0, 3), [1, 2, 3])
    }


    @TestCase
    func copyToOverlapIsMemmove(): Unit {
        let a = [1, 2, 3, 4, 5]
        a.copyTo(a, 0, 2, 3)
        @Expect(arrStr(a), "1,2,1,2,3,")
    }

    @TestCase
    func copyToRangesAndBoundaries(): Unit {
        let src = [1, 2, 3, 4, 5]
        let dst = Array<Int64>(5, { i => -1 })
        src.copyTo(dst, 1, 2, 3)
        @Expect(arrStr(dst), "-1,-1,2,3,4,")
        let d3 = [9, 9, 9]
        src.copyTo(d3, 0, 0, 0)
        @Expect(arrStr(d3), "9,9,9,")
        src.copyTo(d3, 5, 0, 0)
        src.copyTo(d3, 0, 3, 0)
        @AssertThrows[IllegalArgumentException]({ src.copyTo(d3, 0, 0, -1) })
        @AssertThrows[IndexOutOfBoundsException]({ src.copyTo(d3, 2, 0, 4) })
        @AssertThrows[IndexOutOfBoundsException]({ src.copyTo(d3, 0, 2, 2) })
    }


    @TestCase
    func swapOobThrowsIllegalArgument(): Unit {
        @AssertThrows[IllegalArgumentException]({ let a = [1, 2, 3]; a.swap(0, 3) })
        @AssertThrows[IllegalArgumentException]({ let a = [1, 2, 3]; a.swap(-1, 1) })
        let ok = [1, 2, 3]
        ok.swap(0, 2)
        ok.swap(1, 1)
        @Expect(arrStr(ok), "3,2,1,")
    }

    @TestCase
    func splitAtOobThrowsIllegalArgument(): Unit {
        let a = [1, 2, 3, 4]
        let (h, t) = a.splitAt(2)
        @Expect(h, [1, 2])
        @Expect(t, [3, 4])
        @AssertThrows[IllegalArgumentException]({ a.splitAt(9) })
        @AssertThrows[IllegalArgumentException]({ a.splitAt(-1) })
    }

    @TestCase
    func sliceAndCloneRangeOobThrowIndexOob(): Unit {
        @AssertThrows[IndexOutOfBoundsException]({ let _ = [1, 2, 3].slice(1, 9) })
        @AssertThrows[IndexOutOfBoundsException]({ let _ = [1, 2, 3].slice(-1, 2) })
        @AssertThrows[IndexOutOfBoundsException]({ let _ = [1, 2, 3].slice(0, -1) })
        @AssertThrows[IndexOutOfBoundsException]({ let _ = [1, 2, 3, 4, 5].clone(0..9) })
        @AssertThrows[IndexOutOfBoundsException]({ let _ = [1, 2, 3, 4, 5].clone(3..1) })
    }


    @TestCase
    func getReturnsOption(): Unit {
        let a = [1, 2, 3, 2, 1]
        @Expect(a.get(0).getOrThrow(), 1)
        @Expect(getAt(a, 9).isNone(), true)
        @Expect(getAt(a, -1).isNone(), true)
    }


    @TestCase
    func eagerSkipTakeStep(): Unit {
        @Expect([1, 2, 3, 4].skip(2), [3, 4])
        @Expect([1, 2, 3].skip(9).size, 0)
        @Expect([1, 2, 3, 4].take(2), [1, 2])
        @Expect([1, 2, 3].take(9), [1, 2, 3])
        @Expect([1, 2, 3, 4, 5].step(2), [1, 3, 5])
        @Expect([1, 2, 3].step(1), [1, 2, 3])
        @AssertThrows[IllegalArgumentException]({ let _ = [1, 2, 3].skip(-1) })
        @AssertThrows[IllegalArgumentException]({ let _ = [1, 2, 3].take(-1) })
        @AssertThrows[IllegalArgumentException]({ let _ = [1, 2, 3].step(0) })
    }


    @TestCase
    func flattenVariants(): Unit {
        let ea: Array<Int64> = []
        let eaa: Array<Array<Int64>> = []
        @Expect([[1, 2], [3], [4, 5]].flatten(), [1, 2, 3, 4, 5])
        @Expect([[1], ea, [2]].flatten(), [1, 2])
        @Expect(eaa.flatten().size, 0)
        @Expect([ea, ea].flatten().size, 0)
    }

    @TestCase
    func zipIntersperseEnumerate(): Unit {
        @Expect([1, 2, 3].zip([10, 20]).size, 2)
        @Expect([1, 2, 3].zip([10, 20])[0][0], 1)
        @Expect([1, 2, 3].zip([10, 20])[0][1], 10)
        let zArr = [1, 2, 3]
        @Expect(zArr.zip(zArr).size, 3)
        @Expect([1, 2, 3].intersperse(0), [1, 0, 2, 0, 3])
        let ea: Array<Int64> = []
        @Expect(ea.intersperse(9).size, 0)
        @Expect([7].intersperse(9), [7])
        let m = [10, 20, 30].enumerate()
        @Expect(m.size, 3)
        @Expect(m[0][0], 0)
        @Expect(m[0][1], 10)
        @Expect(m[2][0], 2)
        @Expect(m[2][1], 30)
    }


    @TestCase
    func removePrefixSuffixLiteralSemantics(): Unit {
        @Expect([1, 2, 3, 1, 2].removePrefix([1, 2]), [3, 1, 2])
        @Expect([1, 2, 1, 3].removePrefix([2, 1]), [1, 2, 1, 3])
        @Expect([1, 2].removePrefix([9]), [1, 2])
        @Expect([1, 2].removePrefix([1, 2, 3]), [1, 2])
        @Expect([1, 2, 3, 2, 3].removeSuffix([2, 3]), [1, 2, 3])
        @Expect([1, 1, 2, 3, 1].trimStart([1]), [2, 3, 1])
        @Expect([1, 2, 3, 3, 1].trimEnd([1, 3]), [1, 2])
        @Expect([1, 1, 2, 3].trimStart({ v => v == 1 }), [2, 3])
        @Expect([1, 2, 4, 4].trimEnd({ v => v > 2 }), [1, 2])
    }
}
