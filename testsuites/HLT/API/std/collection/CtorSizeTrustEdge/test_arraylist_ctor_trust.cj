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

class LyingColl <: Collection<Int64> {
    let items: ArrayList<Int64>
    let declaredSize: Int64
    init(items: ArrayList<Int64>, declaredSize: Int64) {
        this.items = items
        this.declaredSize = declaredSize
    }
    public prop size: Int64 {
        get() { declaredSize }
    }
    public func isEmpty(): Bool {
        declaredSize == 0
    }
    public func toArray(): Array<Int64> {
        items.toArray()
    }
    public func iterator(): Iterator<Int64> {
        LyingIter(items.toArray())
    }
}

class LyingIter <: Iterator<Int64> {
    let arr: Array<Int64>
    var pos: Int64 = 0
    init(arr: Array<Int64>) {
        this.arr = arr
    }
    public func next(): Option<Int64> {
        if (pos >= arr.size) { return None }
        let v = arr[pos]
        pos += 1
        return Some(v)
    }
}

func mkLying(actual: Int64, declared: Int64): LyingColl {
    let items = ArrayList<Int64>()
    for (i in 0..actual) { items.add(100 + i) }
    return LyingColl(items, declared)
}

@Test
class TestArrayListCtorTrust {
    @TestCase
    func arrayListCtorOverDeclaredYieldsActual(): Unit {
        var noThrow = false
        var size: Int64 = -1
        try {
            let c = ArrayList<Int64>(mkLying(3, 10))
            noThrow = true
            size = c.size
        } catch (e: Exception) {
        }
        @Expect(noThrow, true)
        @Expect(size, 3)
    }

    @TestCase
    func arrayListCtorOverDeclaredContentPure(): Unit {
        var pure = false
        try {
            let c = ArrayList<Int64>(mkLying(3, 10))
            pure = c.size == 3
            if (pure) {
                for (i in 0..3) {
                    if (c.get(i) != Some(100 + i)) { pure = false }
                }
            }
        } catch (e: Exception) {
            pure = false
        }
        @Expect(pure, true)
    }

    @TestCase
    func arrayListCtorUnderDeclaredConsumesIterator(): Unit {
        let c = ArrayList<Int64>(mkLying(10, 3))
        @Expect(c.size, 10)
    }

    @TestCase
    func arrayListCtorHonestSourceCorrect(): Unit {
        let c = ArrayList<Int64>([7, 8, 9])
        @Expect(c.size, 3)
        @Expect(c[0], 7)
        @Expect(c[2], 9)
    }
}
