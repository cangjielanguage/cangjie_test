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
import std.collection.concurrent.*
import std.unittest.*
import std.unittest.testmacro.*

class Boom <: Exception {
    public init() {
        super("boom")
    }
}

class BoolHolder {
    var value = false
}

var calls = 0

func boomAt3(x: Int64): Bool {
    calls += 1
    if (calls >= 3) { throw Boom() }
    return x % 2 == 0
}

func boomAt3KV(k: Int64, v: Int64): Bool {
    calls += 1
    if (calls >= 3) { throw Boom() }
    return k % 2 == 0
}

func evenThenBoomOn3(x: Int64): Bool {
    calls += 1
    if (calls >= 3) { throw Boom() }
    return x % 2 == 0
}

func boomOn3(x: Int64): Unit {
    if (x == 3) { throw Boom() }
}

@Test
class TestCallbackThrowAtomicity {
    @TestCase
    func alRemoveIfThrowAtomic(): Unit {
        let a = ArrayList<Int64>([0, 1, 2, 3, 4, 5, 6, 7])
        calls = 0
        var threw = false
        try {
            a.removeIf(boomAt3)
        } catch (e: Exception) {
            threw = true
        }
        @Expect(threw, true)
        @Expect(a.size, 8)
        let seen = HashSet<Int64>()
        var uniq = true
        for (x in a) {
            if (!seen.add(x)) { uniq = false }
        }
        @Expect(uniq, true)
        var cnt = 0
        for (x in a) { cnt += 1 }
        @Expect(cnt, 8)
        let want = ArrayList<Int64>([0, 1, 2, 3, 4, 5, 6, 7])
        let used = ArrayList<Bool>()
        for (_i in 0..8) { used.add(false) }
        var msOk = true
        for (x in a) {
            var found = false
            for (j in 0..8) {
                if (!used[j] && want[j] == x) { used[j] = true; found = true; break }
            }
            if (!found) { msOk = false }
        }
        @Expect(msOk, true)
    }

    @TestCase
    func hmRemoveIfThrowPartialParity(): Unit {
        let hm = HashMap<Int64, Int64>()
        for (i in 1..7) { hm.add(i, i * 10) }
        calls = 0
        try {
            hm.removeIf(boomAt3KV)
        } catch (e: Exception) {
        }
        @Expect(hm.size, 5)
        @Expect(hm.get(2).isNone(), true)
    }

    @TestCase
    func hsRemoveIfThrowPartialParity(): Unit {
        let hs = HashSet<Int64>()
        for (i in 1..7) { hs.add(i) }
        calls = 0
        try {
            hs.removeIf(evenThenBoomOn3)
        } catch (e: Exception) {
        }
        @Expect(hs.size, 5)
    }

    @TestCase
    func tsTmRemoveIfThrowPartialParity(): Unit {
        let ts = TreeSet<Int64>()
        for (i in 1..7) { ts.add(i) }
        calls = 0
        try {
            ts.removeIf(evenThenBoomOn3)
        } catch (e: Exception) {
        }
        @Expect(ts.size, 5)
        @Expect(ts.contains(2), false)
        let tm = TreeMap<Int64, Int64>()
        for (i in 1..7) { tm.add(i, i * 10) }
        calls = 0
        try {
            tm.removeIf(boomAt3KV)
        } catch (e: Exception) {
        }
        @Expect(tm.size, 5)
    }

    @TestCase
    func llRemoveIfThrowPartialParity(): Unit {
        let ll = LinkedList<Int64>([1, 2, 3, 4, 5, 6])
        calls = 0
        try {
            ll.removeIf(boomAt3)
        } catch (e: Exception) {
        }
        @Expect(ll.size, 5)
    }

    @TestCase
    func forEachThrowNoModification(): Unit {
        let c = ArrayList<Int64>([1, 2, 3, 4])
        try {
            c.forEach(boomOn3)
        } catch (e: Exception) {
        }
        @Expect(c.size, 4)
        let hm2 = HashMap<Int64, Int64>()
        for (i in 1..5) { hm2.add(i, i) }
        try {
            hm2.forEach({ k, v => if (k == 3) { throw Boom() } })
        } catch (e: Exception) {
        }
        @Expect(hm2.size, 4)
    }

    @TestCase
    func functionalThrowOriginalUntouched(): Unit {
        let d = ArrayList<Int64>([1, 2, 3])
        try {
            let _ = d.filter({ x => if (x == 2) { throw Boom() }; true })
        } catch (e: Exception) {
        }
        @Expect(d.size, 3)
        let hm3 = HashMap<Int64, Int64>()
        for (i in 1..5) { hm3.add(i, i) }
        try {
            let _ = hm3.mapValues({ k, v => if (v == 2) { throw Boom() }; v * 2 })
        } catch (e: Exception) {
        }
        @Expect(hm3.size, 4)
    }

    @TestCase
    func chmEntryViewThrowDoesNotPersist(): Unit {
        let chm = ConcurrentHashMap<Int64, Int64>()
        chm.add(1, 1)
        var threw = false
        try {
            chm.entryView(1, { ev => ev.value = Some(99); throw Boom() })
        } catch (e: Exception) {
            threw = true
        }
        @Expect(threw, true)
        @Expect(chm.get(1).getOrThrow(), 1)
    }
}
