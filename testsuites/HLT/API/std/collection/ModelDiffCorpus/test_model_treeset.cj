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

func sortedFindCeil(oracle: ArrayList<(Int64, Int64)>, mark: Int64, inclusive: Bool): Int64 {
    for (i in 0..oracle.size) {
        let (k, _) = oracle[i]
        if (inclusive && k >= mark) {
            return i
        }
        if (!inclusive && k > mark) {
            return i
        }
    }
    return -1
}

@Test
class TestModelDiffTreeSet {
    @TestCase
    func randomOpsAgainstTreeSetOracle(): Unit {

    var totalBad = 0
    for (seed in 1..31) {
        let rng = ModelRng(seed)
        let s = TreeSet<Int64>()
        let oracle = ArrayList<(Int64, Int64)>()
        var bad = 0
        var first = ""
        for (i in 0..300) {
            let op = rng.below(100)
            if (op < 50) {
                let k = rng.below(60)
                let added = s.add(k)
                let idx = sortedFind(oracle, k)
                if (added != (idx < 0) && first == "") {
                    first = "seed=${seed} i=${i} add ${k} ret ${added} want ${idx < 0}"
                }
                if (added != (idx < 0)) {
                    bad += 1
                }
                let _ = sortedUpsert(oracle, k, i)
            } else if (op < 70) {
                var k = rng.below(60)
                if (oracle.size > 0 && rng.below(10) < 7) {
                    let idx = rng.below(oracle.size)
                    let (ek, _) = oracle[idx]
                    k = ek
                }
                let removed = s.remove(k)
                let idx = sortedFind(oracle, k)
                if (removed != (idx >= 0) && first == "") {
                    first = "seed=${seed} i=${i} remove ${k} ret ${removed} want ${idx >= 0}"
                }
                if (removed != (idx >= 0)) {
                    bad += 1
                }
                if (idx >= 0) {
                    let _ = oracle.remove(at: idx)
                }
            } else if (op < 85) {
                let k = rng.below(60)
                if (s.contains(k) != (sortedFind(oracle, k) >= 0) && first == "") {
                    first = "seed=${seed} i=${i} contains ${k} mismatch"
                }
                if (s.contains(k) != (sortedFind(oracle, k) >= 0)) {
                    bad += 1
                }
            } else if (op < 94) {
                let mark = rng.below(70)
                let inclusive = rng.below(10) < 5
                let f = s.forward(mark, inclusive: inclusive)
                let startIdx = sortedFindCeil(oracle, mark, inclusive)
                var okNav = true
                try {
                    let n = f.next()
                    if (startIdx < 0) {
                        if (!n.isNone()) {
                            okNav = false
                        }
                    } else {
                        let (wk, _) = oracle[startIdx]
                        if (n.isNone() || n.getOrThrow() != wk) {
                            okNav = false
                        }
                    }
                } catch (e: Exception) {
                    okNav = false
                }
                if (!okNav && first == "") {
                    first = "seed=${seed} i=${i} forward ${mark} inc=${inclusive} mismatch"
                }
                if (!okNav) {
                    bad += 1
                }
            } else {
                let c = s.clone()
                c.add(999999)
                if (c.size != oracle.size + 1 && first == "") {
                    first = "seed=${seed} i=${i} clone-size ${c.size} want ${oracle.size + 1}"
                }
                if (c.size != oracle.size + 1) {
                    bad += 1
                }
            }
            if (s.size != oracle.size && first == "") {
                first = "seed=${seed} i=${i} op=${op} size ${s.size} vs ${oracle.size}"
            }
            if (s.size != oracle.size) {
                bad += 1
            }
            if (i % 8 == 7) {
                var okIter = s.size == oracle.size
                var j = 0
                try {
                    for (v in s) {
                        if (j >= oracle.size) {
                            okIter = false
                            break
                        }
                        let (wk, _) = oracle[j]
                        if (v != wk) {
                            okIter = false
                            break
                        }
                        j += 1
                    }
                    if (okIter && j != oracle.size) {
                        okIter = false
                    }
                } catch (e: Exception) {
                    okIter = false
                }
                if (!okIter && first == "") {
                    first = "seed=${seed} i=${i} iterate-order mismatch"
                }
                if (!okIter) {
                    bad += 1
                }
            }
        }
        if (bad > 0) {
            totalBad += bad
            println("bad=${bad} first=${first}")
        } else {
        }
    }
    @Expect(totalBad, 0)
    }
}
