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

class EvilCollH <: Collection<Int64> {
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
        RealIterH(items.toArray())
    }
}

class RealIterH <: Iterator<Int64> {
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

func underDeclaredH(actual: Int64, declared: Int64): EvilCollH {
    let src = ArrayList<Int64>()
    for (i in 0..actual) { src.add(1000 + i) }
    EvilCollH(src, declared)
}

@Test
class TestJtregListCorpus {
    @TestCase
    func addAllUnderestimateCollectsAll(): Unit {
        let al = ArrayList<Int64>()
        let _ = al.add(all: underDeclaredH(10, 3))
        @Expect(al.size, 10)
    }

    @TestCase
    func copyCtorUnderestimateCollectsAll(): Unit {
        let ll = LinkedList<Int64>(underDeclaredH(10, 3))
        @Expect(ll.size, 10)
        var ok = true
        var i = 0
        for (v in ll) {
            if (v != 1000 + i) { ok = false }
            i += 1
        }
        @Expect(ok, true)
        @Expect(i, 10)
    }

    @TestCase
    func addAllUnderestimateHashSet(): Unit {
        let hs = HashSet<Int64>()
        let _ = hs.add(all: underDeclaredH(10, 3))
        @Expect(hs.size, 10)
    }

    @TestCase
    func addAllLargeCleanSource(): Unit {
        let big = ArrayList<Int64>()
        for (i in 0..50000) { big.add(i) }
        let cp = ArrayList<Int64>()
        let _ = cp.add(all: big)
        @Expect(cp.size, 50000)
        var ok = true
        for (i in 0..50000) {
            if (cp.get(i).getOrThrow() != i) { ok = false }
        }
        @Expect(ok, true)
    }

    @TestCase
    func nullValueRemoveHashMap(): Unit {
        let hm = HashMap<String, Option<Int64>>()
        hm.add("bananas", None)
        let ksSnap = ArrayList<String>()
        for (k in hm.keys()) { ksSnap.add(k) }
        let r = hm.remove("bananas")
        @Expect(r.isSome(), true)
        @Expect(r.getOrThrow().isNone(), true)
        let _ = hm.remove(all: ksSnap)
        @Expect(hm.size, 0)
    }

    @TestCase
    func nullValueRemoveTreeMap(): Unit {
        let tm = TreeMap<String, Option<Int64>>()
        tm.add("bananas", None)
        let r = tm.remove("bananas")
        @Expect(r.isSome(), true)
        @Expect(r.getOrThrow().isNone(), true)
        @Expect(tm.size, 0)
    }

    @TestCase
    func sortModCountCme(): Unit {
        let alm = ArrayList<Int64>()
        for (i in 0..4) { alm.add(4 - i) }
        let it = alm.iterator()
        let _ = it.next()
        alm.sort()
        var threw = false
        try {
            let _ = it.next()
        } catch (e: Exception) {
            threw = e.toString().contains("ConcurrentModificationException")
        }
        @Expect(threw, true)
    }

    @TestCase
    func removeRangeFreshIterator(): Unit {
        let al = ArrayList<Int64>()
        for (i in 0..10) { al.add(i) }
        al.remove(2..5)
        @Expect(al.size, 7)
        var ok = true
        var pos = 0
        for (v in al) {
            if (pos < 2) {
                if (v != pos) { ok = false }
            } else {
                if (v != pos + 3) { ok = false }
            }
            pos += 1
        }
        @Expect(ok, true)
        @Expect(pos, 7)
    }

    @TestCase
    func emptyIteratorContract(): Unit {
        let eal = ArrayList<Int64>()
        let ehm = HashMap<Int64, Int64>()
        let ets = TreeSet<Int64>()
        let eql = LinkedList<Int64>()
        let its: Array<Iterator<Int64>> = [eal.iterator(), ets.iterator(), eql.iterator()]
        var ok = true
        for (it in its) {
            if (it.next().isSome()) { ok = false }
            if (it.next().isSome() || it.next().isSome()) { ok = false }
        }
        let eitM = ehm.iterator()
        if (eitM.next().isSome()) { ok = false }
        let eitK = ehm.keys().iterator()
        if (eitK.next().isSome()) { ok = false }
        @Expect(ok, true)
    }

    @TestCase
    func nCopiesEqualitySnapshot(): Unit {
        let nc = ArrayList<Int64>()
        for (_ in 0..10) { nc.add(42) }
        let nc2 = ArrayList<Int64>()
        for (_ in 0..10) { nc2.add(42) }
        let eq = nc == nc2
        let snap = nc.toArray()
        let _ = nc.add(43)
        @Expect(eq, true)
        @Expect(snap.size, 10)
        @Expect(snap[0], 42)
        @Expect(nc.size, 11)
    }

    @TestCase
    func replaceExistingHashMap(): Unit {
        let hm = HashMap<Int64, Int64>()
        hm.add(1, 10)
        let rOld = hm.replace(1, 20)
        let rMiss = hm.replace(99, 5)
        @Expect(rOld.getOrThrow(), 10)
        @Expect(hm.get(1).getOrThrow(), 20)
        @Expect(rMiss.isNone(), true)
        @Expect(hm.size, 1)
    }

    @TestCase
    func replaceExistingTreeMap(): Unit {
        let tm = TreeMap<Int64, Int64>()
        tm.add(1, 10)
        let rOld = tm.replace(1, 20)
        let rMiss = tm.replace(99, 5)
        @Expect(rOld.getOrThrow(), 10)
        @Expect(tm.get(1).getOrThrow(), 20)
        @Expect(rMiss.isNone(), true)
        @Expect(tm.size, 1)
    }

    @TestCase
    func toarraySnapshotHashMap(): Unit {
        let hm = HashMap<Int64, Int64>()
        for (k in 0..10) { hm.add(k, k * 2) }
        let snap = hm.toArray()
        let ref = ArrayList<(Int64, Int64)>(snap)
        @Expect(snap.size, 10)
        var ok = ref.size == 10
        let _ = hm.add(100, 100)
        let _ = hm.remove(0)
        for (kv in snap) {
            let g0 = ref.get(kv[0]).getOrThrow()
            if (g0[1] != kv[1]) { ok = false }
        }
        @Expect(ok, true)
        @Expect(hm.get(0).isNone(), true)
        @Expect(hm.get(100).getOrThrow(), 100)
    }
}
