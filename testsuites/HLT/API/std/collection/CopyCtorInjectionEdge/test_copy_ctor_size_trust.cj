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

class PairLying <: Collection<(Int64, Int64)> {
    let items: ArrayList<(Int64, Int64)>
    let declaredSize: Int64
    init(items: ArrayList<(Int64, Int64)>, declaredSize: Int64) {
        this.items = items
        this.declaredSize = declaredSize
    }
    public prop size: Int64 {
        get() { declaredSize }
    }
    public func isEmpty(): Bool {
        declaredSize == 0
    }
    public func toArray(): Array<(Int64, Int64)> {
        items.toArray()
    }
    public func iterator(): Iterator<(Int64, Int64)> {
        PairLyingIter(items.toArray())
    }
}

class PairLyingIter <: Iterator<(Int64, Int64)> {
    let arr: Array<(Int64, Int64)>
    var pos: Int64 = 0
    init(arr: Array<(Int64, Int64)>) {
        this.arr = arr
    }
    public func next(): Option<(Int64, Int64)> {
        if (pos >= arr.size) { return None }
        let v = arr[pos]
        pos += 1
        return Some(v)
    }
}

func mkLying(n: Int64, declared: Int64): LyingColl {
    let items = ArrayList<Int64>()
    for (i in 0..n) { items.add(i) }
    return LyingColl(items, declared)
}

func mkPairLying(n: Int64, declared: Int64): PairLying {
    let items = ArrayList<(Int64, Int64)>()
    for (i in 0..n) { items.add((i, i * 10)) }
    return PairLying(items, declared)
}

@Test
class TestCopyCtorSizeTrust {
    @TestCase
    func arrayListCtorUnderDeclaredConsumesIterator(): Unit {
        let al = ArrayList<Int64>(mkLying(10, 3))
        @Expect(al.size, 10)
    }

    @TestCase
    func hashSetCtorUnderDeclaredConsumesIterator(): Unit {
        let hs = HashSet<Int64>(mkLying(10, 3))
        @Expect(hs.size, 10)
    }

    @TestCase
    func hashMapCtorUnderDeclaredConsumesIterator(): Unit {
        let hm = HashMap<Int64, Int64>(mkPairLying(10, 3))
        @Expect(hm.size, 10)
    }

    @TestCase
    func treeSetCtorUnderDeclaredRobust(): Unit {
        let ts = TreeSet<Int64>(mkLying(10, 3))
        @Expect(ts.size, 10)
    }

    @TestCase
    func treeMapCtorUnderDeclaredRobust(): Unit {
        let tm = TreeMap<Int64, Int64>(mkPairLying(10, 3))
        @Expect(tm.size, 10)
    }

    @TestCase
    func arrayListCtorOverDeclaredNoGhostElements(): Unit {
        let al = ArrayList<Int64>(mkLying(3, 10))
        @Expect(al.size, 3)
        var cnt = 0
        for (_x in al) { cnt += 1 }
        @Expect(cnt, al.size)
        for (i in 0..al.size) {
            @Expect(al.get(i).isSome(), true)
        }
    }

    @TestCase
    func hashSetCtorOverDeclaredSizeExact(): Unit {
        let hs = HashSet<Int64>(mkLying(3, 10))
        @Expect(hs.size, 3)
    }

    @TestCase
    func treeSetCtorOverDeclaredSizeExact(): Unit {
        let ts = TreeSet<Int64>(mkLying(3, 10))
        @Expect(ts.size, 3)
    }

    @TestCase
    func hashMapCtorOverDeclaredSizeExact(): Unit {
        let hm = HashMap<Int64, Int64>(mkPairLying(3, 10))
        @Expect(hm.size, 3)
    }

    @TestCase
    func treeMapCtorOverDeclaredSizeExact(): Unit {
        let tm = TreeMap<Int64, Int64>(mkPairLying(3, 10))
        @Expect(tm.size, 3)
    }

    @TestCase
    func hashMapAddAllUnderDeclaredConsumesIterator(): Unit {
        let hm = HashMap<Int64, Int64>()
        hm.add(all: mkPairLying(10, 3))
        @Expect(hm.size, 10)
    }

    @TestCase
    func arrayListAddAllAtUnderDeclaredConsumesIterator(): Unit {
        let al = ArrayList<Int64>([1, 2, 3])
        al.add(all: mkLying(10, 3), at: 1)
        @Expect(al.size, 13)
    }
}
