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
class TestModelDiffTreeMap {
    @TestCase
    func randomOpsAgainstTreeMapOracle(): Unit {

    var totalBad = 0
    for (seed in 1..31) {
        let rng = ModelRng(seed)
        let m = TreeMap<Int64, Int64>()
        let oracle = ArrayList<(Int64, Int64)>()
        var bad = 0
        var first = ""
        var counter = 0
        for (i in 0..300) {
            counter += 1
            let op = rng.below(100)
            if (op < 45) {
                let k = rng.below(60)
                let v = counter
                let old = m.add(k, v)
                let expected = sortedUpsert(oracle, k, v)
                if (!optSameI(old, expected) && first == "") {
                    first = "seed=${seed} i=${i} add ${k} old-mismatch"
                }
                if (!optSameI(old, expected)) {
                    bad += 1
                }
            } else if (op < 65) {
                var k = rng.below(60)
                if (oracle.size > 0 && rng.below(10) < 7) {
                    let idx = rng.below(oracle.size)
                    let (ek, _) = oracle[idx]
                    k = ek
                }
                let removed = m.remove(k)
                let idx = sortedFind(oracle, k)
                if (idx >= 0) {
                    let (ek, ev) = oracle[idx]
                    let _ = oracle.remove(at: idx)
                    if (!optSameI(removed, Some(ev)) && first == "") {
                        first = "seed=${seed} i=${i} remove ${k} got ${removed} want ${ev}"
                    }
                    if (!optSameI(removed, Some(ev))) {
                        bad += 1
                    }
                } else {
                    if (!removed.isNone() && first == "") {
                        first = "seed=${seed} i=${i} remove ${k} should-be-none"
                    }
                    if (!removed.isNone()) {
                        bad += 1
                    }
                }
            } else if (op < 80) {
                let k = rng.below(60)
                let g = m.get(k)
                let idx = sortedFind(oracle, k)
                var want = Option<Int64>.None
                if (idx >= 0) {
                    let (_, ev) = oracle[idx]
                    want = Some(ev)
                }
                if (!optSameI(g, want) && first == "") {
                    first = "seed=${seed} i=${i} get ${k} mismatch"
                }
                if (!optSameI(g, want)) {
                    bad += 1
                }
            } else if (op < 90) {
                let mark = rng.below(70)
                let inclusive = rng.below(10) < 5
                let f = m.forward(mark, inclusive: inclusive)
                let startIdx = sortedFindCeil(oracle, mark, inclusive)
                var okNav = true
                try {
                    let n = f.next()
                    if (startIdx < 0) {
                        if (!n.isNone()) {
                            okNav = false
                        }
                    } else {
                        let (wk, wv) = oracle[startIdx]
                        if (n.isNone() || n.getOrThrow()[0] != wk) {
                            okNav = false
                        }
                    }
                } catch (e: Exception) {
                    okNav = false
                }
                if (!okNav && first == "") {
                    first = "seed=${seed} i=${i} forward ${mark} inc=${inclusive} startIdx=${startIdx} mismatch"
                }
                if (!okNav) {
                    bad += 1
                }
            } else {
                let c = m.clone()
                c.add(999999, 1)
                if (c.size != oracle.size + 1 && first == "") {
                    first = "seed=${seed} i=${i} clone-size ${c.size} want ${oracle.size + 1}"
                }
                if (c.size != oracle.size + 1) {
                    bad += 1
                }
            }
            if (m.size != oracle.size && first == "") {
                first = "seed=${seed} i=${i} op=${op} size ${m.size} vs ${oracle.size}"
            }
            if (m.size != oracle.size) {
                bad += 1
            }
            if (i % 8 == 7) {
                var okIter = m.size == oracle.size
                var j = 0
                try {
                    for (kv in m) {
                        if (j >= oracle.size) {
                            okIter = false
                            break
                        }
                        let (wk, wv) = oracle[j]
                        let (k, v) = kv
                        if (k != wk || v != wv) {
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
                if (oracle.size > 0) {
                    let (fk, _) = oracle[0]
                    let (lk, _) = oracle[oracle.size - 1]
                    if (m.first.getOrThrow()[0] != fk || m.last.getOrThrow()[0] != lk) {
                        bad += 1
                        if (first == "") {
                            first = "seed=${seed} i=${i} first/last mismatch"
                        }
                    }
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
