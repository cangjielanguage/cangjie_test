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

class FixedHash <: Hashable & Equatable<FixedHash> {
    let v: Int64
    init(v: Int64) {
        this.v = v
    }
    public func hashCode(): Int64 {
        7
    }
    public operator func ==(that: FixedHash): Bool {
        this.v == that.v
    }
}

func removalKeys(n: Int64): ArrayList<Int64> {
    let out = ArrayList<Int64>()
    var k = 1
    while (k < n * 2) {
        out.add(k)
        k += 2
    }
    return out
}

func iterSumHs(c: HashSet<Int64>): Int64 {
    var s = 0
    for (x in c) { s += x }
    return s
}

func iterSumHm(c: HashMap<Int64, Int64>): Int64 {
    var s = 0
    for (kv in c) { s += kv[1] }
    return s
}

@Test
class TestCollectionScaleCorrectness {
    @TestCase
    func hashSetRemoveAllCorrectAt4096(): Unit {
        let hs = HashSet<Int64>()
        for (i in 0..4096) { hs.add(i) }
        hs.remove(all: removalKeys(4096))
        var cnt = 0
        for (x in hs) { cnt += 1 }
        @Expect(hs.size, 2048)
        @Expect(cnt, 2048)
        @Expect(hs.contains(4094), true)
        @Expect(hs.contains(4095), false)
        @Expect(iterSumHs(hs), 4192256)
    }

    @TestCase
    func hashSetRemoveAllCorrectAt32768(): Unit {
        let hs = HashSet<Int64>()
        for (i in 0..32768) { hs.add(i) }
        hs.remove(all: removalKeys(32768))
        var cnt = 0
        for (x in hs) { cnt += 1 }
        @Expect(hs.size, 16384)
        @Expect(cnt, 16384)
    }

    @TestCase
    func hashMapRemoveAllCorrectAt4096(): Unit {
        let hm = HashMap<Int64, Int64>()
        for (i in 0..4096) { hm.add(i, i) }
        hm.remove(all: removalKeys(4096))
        @Expect(hm.size, 2048)
        @Expect(iterSumHm(hm), 4192256)
    }

    @TestCase
    func treeMapSortedInsert20000Correct(): Unit {
        let tm = TreeMap<Int64, Int64>()
        for (i in 0..20000) { tm.add(i, i) }
        @Expect(tm.size, 20000)
        @Expect(tm.first.getOrThrow()[0], 0)
        @Expect(tm.last.getOrThrow()[0], 19999)
        var cnt = 0
        for (kv in tm) { cnt += 1 }
        @Expect(cnt, 20000)
    }

    @TestCase
    func treeMapDescendingInsert20000Correct(): Unit {
        let tm = TreeMap<Int64, Int64>()
        var i = 20000
        while (i > 0) {
            i -= 1
            tm.add(i, i)
        }
        @Expect(tm.size, 20000)
        @Expect(tm.first.getOrThrow()[0], 0)
        @Expect(tm.last.getOrThrow()[0], 19999)
    }

    @TestCase
    func hashMapFullCollision4096Correct(): Unit {
        let hm = HashMap<FixedHash, Int64>()
        for (i in 0..4096) { hm.add(FixedHash(i), i) }
        @Expect(hm.size, 4096)
        @Expect(hm.get(FixedHash(2048)).getOrThrow(), 2048)
        @Expect(hm.get(FixedHash(0)).getOrThrow(), 0)
        let keys = ArrayList<FixedHash>()
        for (i in 0..4096) { keys.add(FixedHash(i)) }
        hm.remove(all: keys)
        @Expect(hm.size, 0)
        hm.add(FixedHash(1), 1)
        @Expect(hm.size, 1)
        @Expect(hm.get(FixedHash(1)).getOrThrow(), 1)
    }

    @TestCase
    func arrayListIntersperse100kPointCorrect(): Unit {
        let a = ArrayList<Int64>()
        for (i in 0..100000) { a.add(i) }
        let insp = a.intersperse(99)
        @Expect(insp.size, 199999)
        @Expect(insp[0], 0)
        @Expect(insp[1], 99)
        @Expect(insp[2], 1)
        @Expect(insp[199996], 99998)
        @Expect(insp[199998], 99999)
    }

    @TestCase
    func linkedListIntersperse50kCorrect(): Unit {
        let ll = LinkedList<Int64>()
        for (i in 0..50000) { ll.addLast(i) }
        let lli = ll.intersperse(99)
        @Expect(lli.size, 99999)
    }
}
