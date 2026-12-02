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

func dbl2(k: Int64, v: Int64): Int64 {
    return v * 2
}

func keyEven(k: Int64, v: Int64): Bool {
    return k % 2 == 0
}

@Test
class TestHashMapViews {
    @TestCase
    func addReturnsOldValue(): Unit {
        let m = HashMap<Int64, Int64>()
        for (i in 0..5) {
            m.add(i, i * 10)
        }
        let r1 = m.add(100, 1)
        @Expect(r1.isNone(), true)
        let r2 = m.add(100, 2)
        @Expect(r2.getOrThrow(), 1)
        @Expect(m.get(100).getOrThrow(), 2)
    }

    @TestCase
    func keysViewSyncsAddAndRemove(): Unit {
        let m = HashMap<Int64, Int64>()
        for (i in 0..5) {
            m.add(i, i * 10)
        }
        let ks = m.keys()
        @Expect(ks.size, m.size)
        var found = 0
        for (k in ks) {
            if (k >= 0 && k <= 4) {
                found += 1
            }
        }
        @Expect(found, 5)
        m.remove(0)
        @Expect(ks.size, 4)
        m.add(50, 5)
        @Expect(ks.size, 5)
    }

    @TestCase
    func valuesViewSyncsAndSums(): Unit {
        let m = HashMap<Int64, Int64>()
        for (i in 0..5) {
            m.add(i, i * 10)
        }
        m.add(100, 2)
        m.remove(0)
        m.add(50, 5)
        let vs = m.values()
        @Expect(vs.size, m.size)
        var sum = 0
        for (v in vs) {
            sum += v
        }
        @Expect(sum, 10 + 20 + 30 + 40 + 2 + 5)
        m.add(51, 6)
        @Expect(vs.size, 7)
    }

    @TestCase
    func containsAllVariants(): Unit {
        let m2 = HashMap<Int64, Int64>()
        for (i in 0..10) {
            m2.add(i, i)
        }
        @Expect(m2.contains(all: [0, 5, 9]), true)
        @Expect(m2.contains(all: [0, 99]), false)
        @Expect(m2.contains(all: ArrayList<Int64>()), true)
    }

    @TestCase
    func toArrayPairing(): Unit {
        let m2 = HashMap<Int64, Int64>()
        for (i in 0..10) {
            m2.add(i, i)
        }
        let arr = m2.toArray()
        @Expect(arr.size, 10)
        var pairs = 0
        for (kv in arr) {
            let (k, v) = kv
            if (k == v) {
                pairs += 1
            }
        }
        @Expect(pairs, 10)
    }

    @TestCase
    func mapValuesAndFilter(): Unit {
        let m2 = HashMap<Int64, Int64>()
        for (i in 0..10) {
            m2.add(i, i)
        }
        let mm = m2.mapValues(dbl2)
        @Expect(mm.size, 10)
        @Expect(mm.get(5).getOrThrow(), 10)
        let mf = m2.filter(keyEven)
        @Expect(mf.size, 5)
    }

    @TestCase
    func removeAllByKeyCollection(): Unit {
        let m2 = HashMap<Int64, Int64>()
        for (i in 0..10) {
            m2.add(i, i)
        }
        m2.remove(all: [0, 1, 2, 3, 4])
        @Expect(m2.size, 5)
        @Expect(m2.contains(5) && m2.contains(9), true)
    }

    @TestCase
    func entryViewSetAndRemoveWithNone(): Unit {
        let m2 = HashMap<Int64, Int64>()
        for (i in 0..10) {
            m2.add(i, i)
        }
        m2.remove(all: [0, 1, 2, 3, 4])
        let ev = m2.entryView(5)
        @Expect(ev.key, 5)
        @Expect(ev.value.getOrThrow(), 5)
        ev.value = Some(55)
        @Expect(m2.get(5).getOrThrow(), 55)
        ev.value = Option<Int64>.None
        @Expect(m2.get(5).isNone(), true)
        @Expect(m2.size, 4)
    }

    @TestCase
    func addAllSelfSafe(): Unit {
        let m2 = HashMap<Int64, Int64>()
        for (i in 0..10) {
            m2.add(i, i)
        }
        m2.remove(all: [0, 1, 2, 3, 4])
        m2.add(all: m2)
        @Expect(m2.size, 5)
    }

    @TestCase
    func toStringContainsPairFormat(): Unit {
        let m2 = HashMap<Int64, Int64>()
        for (i in 0..10) {
            m2.add(i, i)
        }
        m2.remove(all: [0, 1, 2, 3, 4])
        @Expect(m2.toString().contains("(6, 6)"), true)
        @Expect(m2.toString().contains("(9, 9)"), true)
    }
}
