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
    for (i in 0..actual) { items.add(1000 + i) }
    return LyingColl(items, declared)
}

@Test
class TestAddAllAt {
    @TestCase
    func addAllAtHeadConsumesIterator(): Unit {
        let c = ArrayList<Int64>([9, 9, 9])
        c.add(all: mkLying(10, 3), at: 0)
        @Expect(c.size, 13)
    }

    @TestCase
    func addAllAtMidConsumesIterator(): Unit {
        let c = ArrayList<Int64>([9, 9, 9])
        c.add(all: mkLying(10, 3), at: 2)
        @Expect(c.size, 13)
    }

    @TestCase
    func addAllAtTailConsumesIterator(): Unit {
        let c = ArrayList<Int64>([9, 9, 9])
        c.add(all: mkLying(10, 3), at: 3)
        @Expect(c.size, 13)
    }

    @TestCase
    func addAllAtHonestSourcePreservesContent(): Unit {
        let c = ArrayList<Int64>([9, 9, 9])
        let honest = ArrayList<Int64>([1000, 1001, 1002])
        c.add(all: honest, at: 2)
        @Expect(c.size, 6)
        @Expect(c[2], 1000)
        @Expect(c[4], 1002)
        @Expect(c[5], 9)
    }

    @TestCase
    func overDeclaredThrowsControlled(): Unit {
        let c = ArrayList<Int64>([9, 9, 9])
        var threw = false
        try {
            c.add(all: mkLying(3, 10), at: 0)
        } catch (e: IndexOutOfBoundsException) {
            threw = true
        }
        @Expect(threw, true)
    }
}
