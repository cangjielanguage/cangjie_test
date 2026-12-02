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

class Boom <: Exception {
    public init() {
        super("boom")
    }
}

class EvilColl <: Collection<Int64> {
    let items: ArrayList<Int64>
    let declaredSize: Int64
    let throwAt: Int64
    init(items: ArrayList<Int64>, declaredSize: Int64, throwAt: Int64) {
        this.items = items
        this.declaredSize = declaredSize
        this.throwAt = throwAt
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
        EvilIter(items.toArray(), throwAt)
    }
}

class EvilIter <: Iterator<Int64> {
    let arr: Array<Int64>
    let throwAt: Int64
    var pos: Int64 = 0
    init(arr: Array<Int64>, throwAt: Int64) {
        this.arr = arr
        this.throwAt = throwAt
    }
    public func next(): Option<Int64> {
        if (throwAt > 0 && pos >= throwAt) { throw Boom() }
        if (pos >= arr.size) { return None }
        let v = arr[pos]
        pos += 1
        return Some(v)
    }
}

func mkEvil(n: Int64, declared: Int64, throwAt: Int64): EvilColl {
    let items = ArrayList<Int64>()
    for (i in 0..n) { items.add(i) }
    return EvilColl(items, declared, throwAt)
}

func noDup(a: ArrayList<Int64>): Bool {
    let seen = HashSet<Int64>()
    for (x in a) {
        if (!seen.add(x)) { return false }
    }
    return true
}

func noDupS(s: HashSet<Int64>): Bool {
    var c = 0
    for (_x in s) { c += 1 }
    return c == s.size
}

@Test
class TestCollectionSrcInjection {
    @TestCase
    func addAllIteratorThrowNoCorruption(): Unit {
        for (p in [1, 2, 4]) {
            let al = ArrayList<Int64>()
            try { al.add(all: mkEvil(6, 6, p)) } catch (e: Exception) { }
            var c = 0
            for (_x in al) { c += 1 }
            @Expect(al.size, c)
            @Expect(noDup(al), true)
            let hs = HashSet<Int64>()
            try { hs.add(all: mkEvil(6, 6, p)) } catch (e: Exception) { }
            @Expect(noDupS(hs), true)
        }
    }

    @TestCase
    func addAllOverDeclaredConsumesIterator(): Unit {
        let al = ArrayList<Int64>()
        al.add(all: mkEvil(10, 3, 0))
        @Expect(al.size, 10)
        var c = 0
        for (_x in al) { c += 1 }
        @Expect(c, 10)
    }

    @TestCase
    func addAllUnderDeclaredNoCrash(): Unit {
        let al = ArrayList<Int64>()
        var result = "NO-THROW"
        try {
            al.add(all: mkEvil(3, 10, 0))
            result = "size=${al.size}"
        } catch (e: Exception) {
            result = "THROW"
        }
        @Expect(result.startsWith("THROW") || result == "size=3", true)
    }

    @TestCase
    func hashSetAddAllConsumesIteratorFully(): Unit {
        let hs = HashSet<Int64>()
        hs.add(all: mkEvil(10, 3, 0))
        var c = 0
        for (_x in hs) { c += 1 }
        @Expect(hs.size, 10)
        @Expect(c, 10)
    }

    @TestCase
    func removeAllIteratorThrowNoCorruption(): Unit {
        for (p in [1, 3, 5]) {
            let hs = HashSet<Int64>()
            for (i in 0..20) { hs.add(i) }
            try { hs.remove(all: mkEvil(10, 10, p)) } catch (e: Exception) { }
            @Expect(noDupS(hs), true)
            let hm = HashMap<Int64, Int64>()
            for (i in 0..20) { hm.add(i, i) }
            try { hm.remove(all: mkEvil(10, 10, p)) } catch (e: Exception) { }
            var c2 = 0
            for (kv in hm) { c2 += 1 }
            @Expect(hm.size, c2)
            let ts = TreeSet<Int64>()
            for (i in 0..20) { ts.add(i) }
            try { ts.remove(all: mkEvil(10, 10, p)) } catch (e: Exception) { }
            var c3 = 0
            for (x in ts) { c3 += 1 }
            @Expect(ts.size, c3)
            @Expect(c3 <= 20, true)
        }
    }

    @TestCase
    func containsAllThrowPropagatesIntact(): Unit {
        let hs = HashSet<Int64>()
        for (i in 0..10) { hs.add(i) }
        var threw = false
        try {
            let _ = hs.contains(all: mkEvil(10, 10, 4))
        } catch (e: Exception) {
            threw = true
        }
        @Expect(threw, true)
        @Expect(hs.size, 10)
        let hm = HashMap<Int64, Int64>()
        for (i in 0..10) { hm.add(i, i) }
        var threw2 = false
        try {
            let _ = hm.contains(all: mkEvil(10, 10, 4))
        } catch (e: Exception) {
            threw2 = true
        }
        @Expect(threw2, true)
        @Expect(hm.size, 10)
        let ts = TreeSet<Int64>()
        for (i in 0..10) { ts.add(i) }
        var threw3 = false
        try {
            let _ = ts.contains(all: mkEvil(10, 10, 4))
        } catch (e: Exception) {
            threw3 = true
        }
        @Expect(threw3, true)
        @Expect(ts.size, 10)
    }

    @TestCase
    func containsAllMalformedSourceSemantics(): Unit {
        let hs = HashSet<Int64>()
        for (i in 0..10) { hs.add(i) }
        let over = mkEvil(20, 3, 0)
        let exact = mkEvil(10, 10, 0)
        let under = mkEvil(2, 2, 0)
        @Expect(hs.contains(all: over), false)
        @Expect(hs.contains(all: exact), true)
        @Expect(hs.contains(all: under), true)
    }

    @TestCase
    func addAllCleanSourceBaseline(): Unit {
        let al = ArrayList<Int64>()
        al.add(all: mkEvil(6, 6, 0))
        @Expect(al.size, 6)
        let hs = HashSet<Int64>()
        hs.add(all: mkEvil(6, 6, 0))
        @Expect(hs.size, 6)
        let ll = LinkedList<Int64>()
        for (x in mkEvil(6, 6, 0)) { ll.addLast(x) }
        @Expect(ll.size, 6)
    }
}
