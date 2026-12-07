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

import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

var predCalls = 0
var inspected = 0

func isEven(x: Int64): Bool {
    predCalls += 1
    return x % 2 == 0
}

func evenToTen(x: Int64): Option<Int64> {
    if (x % 2 == 0) {
        return Some(x * 10)
    }
    return Option<Int64>.None
}

func acc(x: Int64): Unit {
    inspected += x
}

func tupleArrayListStr(l: ArrayList<(Int64, Int64)>): String {
    var out = "["
    for (kv in l) {
        let (k, v) = kv
        out = out + "(${k},${v})"
    }
    return out + "]"
}

@Test
class TestIterFuncChains {
    @TestCase
    func takeFilterLazyExactCalls(): Unit {
        let a = ArrayList<Int64>([1, 2, 3, 4, 5, 6])
        predCalls = 0
        let taken = collectArrayList(take(2)(filter(isEven)(a)))
        @Expect(taken, ArrayList<Int64>([2, 4]))
        @Expect(predCalls, 4)
    }

    @TestCase
    func allShortCircuits(): Unit {
        predCalls = 0
        let allR = all(isEven)([1, 2, 3])
        @Expect(allR, false)
        @Expect(predCalls, 1)
    }

    @TestCase
    func anyShortCircuits(): Unit {
        predCalls = 0
        let anyR = any(isEven)([1, 3, 4])
        @Expect(anyR, true)
        @Expect(predCalls, 3)
    }

    @TestCase
    func flattenSkipsEmptyInner(): Unit {
        let nested = ArrayList<ArrayList<Int64>>()
        nested.add(ArrayList<Int64>([1, 2]))
        nested.add(ArrayList<Int64>())
        nested.add(ArrayList<Int64>([3]))
        @Expect(collectArrayList(flatten(nested)), ArrayList<Int64>([1, 2, 3]))
    }

    @TestCase
    func filterMapNoneSkipped(): Unit {
        let a = ArrayList<Int64>([1, 2, 3, 4, 5, 6])
        @Expect(collectArrayList(filterMap(evenToTen)(a)), ArrayList<Int64>([20, 40, 60]))
    }

    @TestCase
    func enumerateExplicitPairs(): Unit {
        let a = ArrayList<Int64>([1, 2, 3, 4, 5, 6])
        let en = collectArray(enumerate(a))
        @Expect(en.size, 6)
        let (e3i, e3v) = en[3]
        @Expect(e3i, 3)
        @Expect(e3v, 4)
    }

    @TestCase
    func stepBeyondSizeTakesFirst(): Unit {
        let a = ArrayList<Int64>([1, 2, 3, 4, 5, 6])
        let st = collectArrayList(step(100)(a))
        @Expect(st.size, 1)
        @Expect(st[0], 1)
        @Expect(collectArrayList(step(2)(a)), ArrayList<Int64>([1, 3, 5]))
    }

    @TestCase
    func inspectPassesThroughWithSideEffect(): Unit {
        let a = ArrayList<Int64>([1, 2, 3, 4, 5, 6])
        inspected = 0
        let after = collectArrayList(inspect(acc)(a))
        @Expect(inspected, 21)
        @Expect(after, a)
    }

    @TestCase
    func concatPartialAndFull(): Unit {
        let a = ArrayList<Int64>([1, 2, 3, 4, 5, 6])
        @Expect(collectArrayList(take(4)(concat(ArrayList<Int64>([7, 8]))(a))), ArrayList<Int64>([1, 2, 3, 4]))
        @Expect(collectArrayList(concat(ArrayList<Int64>([7, 8]))(a)), ArrayList<Int64>([1, 2, 3, 4, 5, 6, 7, 8]))
    }

    @TestCase
    func atReturnsNoneForNegativeOobEmpty(): Unit {
        let a = ArrayList<Int64>([1, 2, 3, 4, 5, 6])
        @Expect(at(-1)(a).isNone(), true)
        @Expect(at(100)(a).isNone(), true)
        @Expect(at(0)(ArrayList<Int64>()).isNone(), true)
        @Expect(at(2)(a).getOrThrow(), 3)
    }

    @TestCase
    func collectHashMapDuplicateKeysLastWins(): Unit {
        let pairs = ArrayList<(Int64, Int64)>([(1, 1), (1, 2), (2, 5)])
        let chm = collectHashMap(pairs)
        @Expect(chm.size, 2)
        @Expect(chm.get(1).getOrThrow(), 2)
    }

    @TestCase
    func collectStringDelimiter(): Unit {
        let a = ArrayList<Int64>([1, 2, 3, 4, 5, 6])
        @Expect(collectString<Int64>(delimiter: ",")(a), "1,2,3,4,5,6")
    }

    @TestCase
    func zipFuncAppliedIterableFirst(): Unit {
        let z = collectArrayList(zip(ArrayList<Int64>([1, 2]))(ArrayList<Int64>([10, 20, 30])))
        @Expect(tupleArrayListStr(z), "[(10,1)(20,2)]")
        let zm = ArrayList<Int64>([1, 2]).zip(ArrayList<Int64>([10, 20, 30]))
        @Expect(tupleArrayListStr(zm), "[(1,10)(2,20)]")
    }

    @TestCase
    func foldSumAndReduceEmpty(): Unit {
        let a = ArrayList<Int64>([1, 2, 3, 4, 5, 6])
        @Expect(fold(0, {
            acc2, x => acc2 + x
        })(a), 21)
        @Expect(reduce({
            x, y => x + y
        })(ArrayList<Int64>()).isNone(), true)
    }

    @TestCase
    func maxMinBasicAndNaN(): Unit {
        let a = ArrayList<Int64>([1, 2, 3, 4, 5, 6])
        @Expect(max(a).getOrThrow(), 6)
        @Expect(min(a).getOrThrow(), 1)
        let nanList = ArrayList<Float64>([1.0, Float64.NaN, 3.0])
        @Expect(max(nanList).getOrThrow(), 3.0)
        @Expect(min(nanList).getOrThrow(), 1.0)
    }

    @TestCase
    func partiallyConsumedIteratorRestCollect(): Unit {
        let a = ArrayList<Int64>([1, 2, 3, 4, 5, 6])
        let itp = a.iterator()
        let _ = itp.next()
        @Expect(collectArrayList(itp), ArrayList<Int64>([2, 3, 4, 5, 6]))
    }
}
