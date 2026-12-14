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

class LyingColl<T> <: Collection<T> {
    let items: ArrayList<T>
    let declaredSize: Int64
    init(items: ArrayList<T>, declaredSize: Int64) {
        this.items = items
        this.declaredSize = declaredSize
    }
    public prop size: Int64 {
        get() { declaredSize }
    }
    public func isEmpty(): Bool {
        declaredSize == 0
    }
    public func toArray(): Array<T> {
        items.toArray()
    }
    public func iterator(): Iterator<T> {
        LyingIter<T>(items.toArray())
    }
}

class LyingIter<T> <: Iterator<T> {
    let arr: Array<T>
    var pos: Int64 = 0
    init(arr: Array<T>) {
        this.arr = arr
    }
    public func next(): Option<T> {
        if (pos >= arr.size) { return None }
        let v = arr[pos]
        pos += 1
        return Some(v)
    }
}

func mkLying(actual: Int64, declared: Int64): LyingColl<Int64> {
    let items = ArrayList<Int64>()
    for (i in 0..actual) { items.add(1000 + i) }
    return LyingColl<Int64>(items, declared)
}

func mkLyingPairs(actual: Int64, declared: Int64): LyingColl<(Int64, Int64)> {
    let items = ArrayList<(Int64, Int64)>()
    for (i in 0..actual) { items.add((i, 5000 + i)) }
    return LyingColl<(Int64, Int64)>(items, declared)
}

@Test
class TestCtorSizeTrust {
    @TestCase
    func hashSetCtorConsumesIteratorFully(): Unit {
        var noThrow = false
        var size: Int64 = -1
        try {
            let hs = HashSet<Int64>(mkLying(10, 3))
            noThrow = true
            size = hs.size
        } catch (e: Exception) {
        }
        @Expect(noThrow, true)
        @Expect(size, 10)
    }

    @TestCase
    func hashMapCtorConsumesIteratorFully(): Unit {
        var noThrow = false
        var size: Int64 = -1
        try {
            let hm = HashMap<Int64, Int64>(mkLyingPairs(10, 3))
            noThrow = true
            size = hm.size
        } catch (e: Exception) {
        }
        @Expect(noThrow, true)
        @Expect(size, 10)
    }

    @TestCase
    func linkedListCtorConsumesIteratorFully(): Unit {
        let ll = LinkedList<Int64>(mkLying(10, 3))
        @Expect(ll.size, 10)
    }

    @TestCase
    func treeSetCtorConsumesIteratorFully(): Unit {
        let ts = TreeSet<Int64>(mkLying(10, 3))
        @Expect(ts.size, 10)
    }

    @TestCase
    func overDeclaredCtorReturnsActual(): Unit {
        let hs = HashSet<Int64>(mkLying(3, 10))
        let ts = TreeSet<Int64>(mkLying(3, 10))
        let ll = LinkedList<Int64>(mkLying(3, 10))
        @Expect(hs.size, 3)
        @Expect(ts.size, 3)
        @Expect(ll.size, 3)
    }
}
