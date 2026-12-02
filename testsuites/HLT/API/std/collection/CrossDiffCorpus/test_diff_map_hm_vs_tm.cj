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

class ModelRng {
    var s: Int64
    init(seed: Int64) {
        this.s = seed % 2147483647
        if (this.s <= 0) {
            this.s += 2147483646
        }
    }
    func next(): Int64 {
        this.s = (this.s * 48271) % 2147483647
        return this.s
    }
    func below(bound: Int64): Int64 {
        return this.next() % bound
    }
}

func optSameI(a: Option<Int64>, b: Option<Int64>): Bool {
    if (a.isNone() && b.isNone()) {
        return true
    }
    if (a.isSome() && b.isSome()) {
        return a.getOrThrow() == b.getOrThrow()
    }
    return false
}

func sortedFind(oracle: ArrayList<(Int64, Int64)>, key: Int64): Int64 {
    for (i in 0..oracle.size) {
        let (k, _) = oracle[i]
        if (k == key) {
            return i
        }
    }
    return -1
}

func sortedUpsert(oracle: ArrayList<(Int64, Int64)>, key: Int64, v: Int64): Option<Int64> {
    for (i in 0..oracle.size) {
        let (k, ov) = oracle[i]
        if (k == key) {
            oracle[i] = (key, v)
            return Some(ov)
        }
        if (k > key) {
            oracle.add((key, v), at: i)
            return Option<Int64>.None
        }
    }
    oracle.add((key, v))
    return Option<Int64>.None
}

func runMapDiff(seed: Int64): Bool {
    let rng = ModelRng(seed)
    let hm = HashMap<Int64, Int64>()
    let tm = TreeMap<Int64, Int64>()
    let oracle = ArrayList<(Int64, Int64)>()
    var counter = 0
    for (i in 0..400) {
        counter += 1
        let op = rng.below(100)
        if (op < 45) {
            let k = rng.below(80)
            let v = counter
            let oh = hm.add(k, v)
            let ot = tm.add(k, v)
            let oo = sortedUpsert(oracle, k, v)
            if (!optSameI(oh, oo) || !optSameI(ot, oo)) {
                return false
            }
        } else if (op < 68) {
            var k = rng.below(80)
            if (oracle.size > 0 && rng.below(10) < 7) {
                k = oracle[rng.below(oracle.size)][0]
            }
            let rh = hm.remove(k)
            let rt = tm.remove(k)
            let idx = sortedFind(oracle, k)
            if (idx >= 0) {
                let (_, ev) = oracle[idx]
                let _ = oracle.remove(at: idx)
                if (!optSameI(rh, Some(ev)) || !optSameI(rt, Some(ev))) {
                    return false
                }
            } else {
                if (!rh.isNone() || !rt.isNone()) {
                    return false
                }
            }
        } else if (op < 80) {
            let k = rng.below(80)
            let gh = hm.get(k)
            let gt = tm.get(k)
            let idx = sortedFind(oracle, k)
            var want = Option<Int64>.None
            if (idx >= 0) {
                want = Some(oracle[idx][1])
            }
            if (!optSameI(gh, want) || !optSameI(gt, want)) {
                return false
            }
        } else if (op < 87) {
            if (oracle.size > 0) {
                let snap = ArrayList<Int64>()
                let take = 1 + rng.below(3)
                for (_t in 0..take) {
                    if (oracle.size > 0) {
                        snap.add(oracle[rng.below(oracle.size)][0])
                    }
                }
                hm.remove(all: snap)
                tm.remove(all: snap)
                for (k in snap) {
                    let idx = sortedFind(oracle, k)
                    if (idx >= 0) {
                        let _ = oracle.remove(at: idx)
                    }
                }
            }
        } else {
            let ch = hm.clone()
            let ct = tm.clone()
            if (ch.size != hm.size || ct.size != tm.size || hm.size != tm.size) {
                return false
            }
            ch.add(999999, 1)
            ct.add(999999, 1)
            if (hm.size != ch.size - 1 || tm.size != ct.size - 1) {
                return false
            }
        }
        if (hm.size != oracle.size || tm.size != oracle.size) {
            return false
        }
        if (i % 8 == 7) {
            var j = 0
            for (kv in tm) {
                if (j >= oracle.size || kv[0] != oracle[j][0] || kv[1] != oracle[j][1]) {
                    return false
                }
                j += 1
            }
            if (j != oracle.size) {
                return false
            }
            let pairs = ArrayList<(Int64, Int64)>()
            for (kv in hm) { pairs.add(kv) }
            pairs.sortBy(stable: true, comparator: { a, b => if (a[0] < b[0]) { Ordering.LT } else if (a[0] > b[0]) { Ordering.GT } else { Ordering.EQ } })
            if (pairs.size != oracle.size) {
                return false
            }
            for (j2 in 0..oracle.size) {
                if (pairs[j2][0] != oracle[j2][0] || pairs[j2][1] != oracle[j2][1]) {
                    return false
                }
            }
        }
    }
    return true
}

@Test
class TestDiffMapHmVsTm {
    @TestCase
    func diffMapSeed1(): Unit {
        @Expect(runMapDiff(1), true)
    }

    @TestCase
    func diffMapSeed7(): Unit {
        @Expect(runMapDiff(7), true)
    }

    @TestCase
    func diffMapSeed13(): Unit {
        @Expect(runMapDiff(13), true)
    }
}
