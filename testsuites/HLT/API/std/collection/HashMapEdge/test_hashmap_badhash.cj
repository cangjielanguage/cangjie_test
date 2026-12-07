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

class BadHash <: Hashable & Equatable<BadHash> {
    let v: Int64
    init(v: Int64) {
        this.v = v
    }
    public func hashCode(): Int64 {
        return 42
    }
    public operator func ==(that: BadHash): Bool {
        return this.v == that.v
    }
}

@Test
class TestHashMapBadHash {
    @TestCase
    func allCollidingKeysMapCorrectness(): Unit {
        let m = HashMap<BadHash, Int64>()
        for (i in 0..200) {
            m.add(BadHash(i), i)
        }
        @Expect(m.size, 200)
        var ok = true
        for (i in 0..200) {
            if (!m.contains(BadHash(i)) || m.get(BadHash(i)).getOrThrow() != i) {
                ok = false
            }
        }
        @Expect(ok, true)
    }

    @TestCase
    func allCollidingKeysRemoveSplit(): Unit {
        let m = HashMap<BadHash, Int64>()
        for (i in 0..200) {
            m.add(BadHash(i), i)
        }
        for (i in 0..100) {
            let _ = m.remove(BadHash(i))
        }
        @Expect(m.size, 100)
        var ok2 = true
        for (i in 100..200) {
            if (!m.contains(BadHash(i))) {
                ok2 = false
            }
        }
        for (i in 0..100) {
            if (m.contains(BadHash(i))) {
                ok2 = false
            }
        }
        @Expect(ok2, true)
    }

    @TestCase
    func allCollidingKeysSet(): Unit {
        let s = HashSet<BadHash>()
        for (i in 0..100) {
            s.add(BadHash(i))
        }
        @Expect(s.size, 100)
        @Expect(s.contains(BadHash(50)), true)
        @Expect(s.contains(BadHash(500)), false)
        let _ = s.remove(BadHash(50))
        @Expect(s.size, 99)
        @Expect(s.contains(BadHash(50)), false)
    }

    @TestCase
    func tinyCapacityGrowthKeepsAll(): Unit {
        let small = HashMap<Int64, Int64>(1)
        for (i in 0..500) {
            small.add(i, i)
        }
        var ok3 = true
        for (i in 0..500) {
            if (small.get(i).getOrThrow() != i) {
                ok3 = false
            }
        }
        @Expect(ok3 && small.size == 500, true)
    }

    @TestCase
    func putRemoveChurnConsistency(): Unit {
        let churn = HashMap<Int64, Int64>()
        var seed: Int64 = 424242
        for (i in 0..2000) {
            seed = (seed * 1103515245 + 12345) % 2147483648
            let k = seed % 300
            if (churn.contains(k)) {
                let _ = churn.remove(k)
            } else {
                churn.add(k, i)
            }
        }
        var ok4 = churn.size <= 300
        for (kv in churn) {
            let (k, v) = kv
            if (v < 0 || v >= 2000) {
                ok4 = false
            }
            if (!churn.contains(k)) {
                ok4 = false
            }
        }
        @Expect(ok4, true)
    }

    @TestCase
    func reserveThenBulkAdd(): Unit {
        let reserveMap = HashMap<Int64, Int64>()
        reserveMap.reserve(1000)
        for (i in 0..1000) {
            reserveMap.add(i, i)
        }
        var ok5 = true
        for (i in 0..1000) {
            if (reserveMap.get(i).getOrThrow() != i) {
                ok5 = false
            }
        }
        @Expect(ok5 && reserveMap.size == 1000, true)
    }
}
