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

class Box {
    var v: Int64
    init(v: Int64) { this.v = v }
}

func opArr(v: Array<Int64>): Array<Int64> { return v }

func mkBoxArr(): Array<Box> { return Array<Box>(1, { i => Box(1) }) }
func mkEmptyArr(): Array<Int64> { return Array<Int64>(0, { i => 0 }) }

func probeArr(body: () -> Unit): String {
    try {
        body()
        return "NO-THROW"
    } catch (e: IllegalArgumentException) {
        return "IAE:${e.message}"
    } catch (e: IndexOutOfBoundsException) {
        return "IOOBE:${e.message}"
    } catch (e: Exception) {
        return "EX:${e.message}"
    }
}

@Test
class TestArraySemantics {
    @TestCase
    func assignSharesBuffer(): Unit {
        let a = opArr([1, 2, 3])
        let b = a
        b[0] = 99
        @Expect(a[0], 99)
    }

    @TestCase
    func paramPassSharesBuffer(): Unit {
        var a = opArr([1, 2, 3])
        func mutate(p: Array<Int64>): Unit { p[1] = 111 }
        mutate(a)
        @Expect(a[1], 111)
    }

    @TestCase
    func cloneIsDeepCopy(): Unit {
        let a = opArr([1, 2, 3])
        let deep = a.clone()
        deep[2] = 77
        @Expect(a[2], 3)
        @Expect(deep[2], 77)
    }

    @TestCase
    func twoDimInnerShares(): Unit {
        let m = Array<Array<Int64>>(2, { i => Array<Int64>(2, { j => i * 10 + j }) })
        let m2 = m
        m2[1][1] = 88
        @Expect(m[1][1], 88)
    }

    @TestCase
    func classElementsAreReferences(): Unit {
        let ca = Array<Box>(2, { i => Box(i) })
        let cb = ca
        cb[0].v = 77
        @Expect(ca[0].v, 77)
    }

    @TestCase
    func classEqualityOnlyViaRefEq(): Unit {
        let c1 = mkBoxArr()
        let c2 = mkBoxArr()
        @Expect(refEq(c1[0], c1[0]), true)
        @Expect(refEq(c1[0], c2[0]), false)
    }

    @TestCase
    func equalityIsElementwise(): Unit {
        @Expect(opArr([1, 2, 3]) == [1, 2, 3], true)
        @Expect(opArr([1, 2, 3]) != [1, 2], true)
        @Expect(Array<Int64>(0, { i => 0 }) == Array<Int64>(0, { i => 1 }), true)
    }

    @TestCase
    func rangeSubscriptReadWrite(): Unit {
        let r = opArr([1, 2, 3, 4, 5])
        @Expect(r[0..2] == [1, 2], true)
        r[1..3] = [22, 33]
        @Expect(r[1], 22)
        @Expect(r[2], 33)
        @Expect(r[3], 4)
    }

    @TestCase
    func rangeWriteValidation(): Unit {
        let r = opArr([1, 2, 3, 4, 5])
        @Expect(probeArr({ => r[0..2] = [1, 2, 3] }).startsWith("IAE:"), true)
        @Expect(probeArr({ => r[3..9] = [1, 2] }).startsWith("IOOBE:"), true)
        @Expect(probeArr({ => let _ = r[3..9] }).startsWith("IOOBE:"), true)
        @Expect(probeArr({ => r[3..1] = [1, 2] }).startsWith("IOOBE:"), true)
    }

    @TestCase
    func initFnAndEmpty(): Unit {
        @Expect(Array<Int64>(4, { i => i * i }) == [0, 1, 4, 9], true)
        let empty = mkEmptyArr()
        @Expect(empty.size, 0)
        @Expect(empty == [], true)
        @Expect(probeArr({ => let _ = empty[0] }).startsWith("IOOBE:"), true)
        @Expect(probeArr({ => empty[0..0] = [] }), "NO-THROW")
        @Expect(Array<Int64>(1, { i => 5 }) == [5], true)
        @Expect(probeArr({ => let _ = Array<Int64>(3, repeat: 7) }), "NO-THROW")
    }

    @TestCase
    func toStringFormat(): Unit {
        @Expect(opArr([1, 2, 3]).toString(), "[1, 2, 3]")
    }

    @TestCase
    func rangeReadSharesBuffer(): Unit {
        let arr = opArr([1, 2, 3])
        let sl = arr[0..2]
        sl[0] = 999
        @Expect(arr[0], 999)
        let arr2 = Array<Int64>(4, { i => i })
        let sl2 = arr2[1..4]
        sl2[2] = 555
        @Expect(arr2[3], 555)
    }
}
