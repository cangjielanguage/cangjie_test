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

@Test
class TestCollectionLoadFactorEdge {
    @TestCase
    func churnAtDefaultCapacityBoundary(): Unit {
        for (n in 8..25) {
            let hm = HashMap<Int64, Int64>()
            for (i in 0..n) { hm.add(i, i) }
            for (r in 0..n / 2) {
                let _ = hm.remove(r)
            }
            for (i in 0..n / 2) { hm.add(i + 100, i) }
            var cnt = 0
            for (kv in hm) { cnt += 1 }
            @Expect(hm.size, n)
            @Expect(cnt, n)
            for (i in 0..n) {
                if (i < n / 2) {
                    @Expect(hm.contains(i), false)
                } else {
                    @Expect(hm.contains(i), true)
                }
            }
            for (i in 0..n / 2) {
                @Expect(hm.contains(i + 100), true)
            }
        }
    }

    @TestCase
    func churnAtBoundaryWithFullCollisions(): Unit {
        for (n in 8..25) {
            let hm = HashMap<FixedHash, Int64>()
            for (i in 0..n) { hm.add(FixedHash(i), i) }
            for (r in 0..n / 2) {
                let _ = hm.remove(FixedHash(r))
            }
            for (i in 0..n / 2) { hm.add(FixedHash(i + 100), i) }
            var cnt = 0
            for (kv in hm) { cnt += 1 }
            @Expect(hm.size, n)
            @Expect(cnt, n)
            for (i in 0..n) {
                if (i < n / 2) {
                    @Expect(hm.contains(FixedHash(i)), false)
                } else {
                    @Expect(hm.get(FixedHash(i)).getOrThrow(), i)
                }
            }
            for (i in 0..n / 2) {
                @Expect(hm.get(FixedHash(i + 100)).getOrThrow(), i)
            }
        }
    }

    @TestCase
    func reserveBoundaryGrowPastThreshold(): Unit {
        for (cap in [16, 32, 64]) {
            let hm = HashMap<Int64, Int64>()
            hm.reserve(cap)
            for (i in 0..cap + cap / 4) { hm.add(i, i) }
            var cnt = 0
            for (kv in hm) { cnt += 1 }
            @Expect(hm.size, cap + cap / 4)
            @Expect(cnt, cap + cap / 4)
            for (i in 0..cap + cap / 4) {
                @Expect(hm.get(i).getOrThrow(), i)
            }
            for (i in 0..cap / 2) {
                let r = hm.remove(i)
                @Expect(r.isNone(), false)
            }
            var cnt2 = 0
            for (_kv in hm) { cnt2 += 1 }
            @Expect(hm.size, cap + cap / 4 - cap / 2)
            @Expect(cnt2, hm.size)
        }
    }

    @TestCase
    func thousandKeyChurnFiveRounds(): Unit {
        let hm = HashMap<Int64, Int64>()
        for (round in 0..5) {
            let base = round * 1000
            for (i in 0..1000) { hm.add(base + i, i) }
            @Expect(hm.size, 1000)
            for (i in 0..1000) {
                let g = hm.get(base + i)
                @Expect(g.isNone(), false)
                @Expect(g.getOrThrow(), i)
            }
            for (i in 0..1000) {
                let r = hm.remove(base + i)
                @Expect(r.isNone(), false)
            }
            @Expect(hm.size, 0)
        }
    }

    @TestCase
    func hashSetChurnAtBoundary(): Unit {
        for (n in 8..25) {
            let hs = HashSet<Int64>()
            for (i in 0..n) { hs.add(i) }
            for (r in 0..n / 2) {
                let _ = hs.remove(r)
            }
            for (i in 0..n / 2) { hs.add(i + 100) }
            var cnt = 0
            for (x in hs) { cnt += 1 }
            @Expect(hs.size, n)
            @Expect(cnt, n)
        }
    }
}
