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

func sortedFindFloor(oracle: ArrayList<(Int64, Int64)>, mark: Int64, inclusive: Bool): Int64 {
    for (i in 0..oracle.size) {
        let idx = oracle.size - 1 - i
        let (k, _) = oracle[idx]
        if (inclusive && k <= mark) {
            return idx
        }
        if (!inclusive && k < mark) {
            return idx
        }
    }
    return -1
}

func runBackwardOps(seed: Int64, ops: Int64): Bool {
    let rng = ModelRng(seed)
    let m = TreeMap<Int64, Int64>()
    let oracle = ArrayList<(Int64, Int64)>()
    var counter = 0
    for (i in 0..ops) {
        counter += 1
        let op = rng.below(100)
        if (op < 45) {
            let k = rng.below(60)
            let v = counter
            let old = m.add(k, v)
            let expected = sortedUpsert(oracle, k, v)
            if (!optSameI(old, expected)) {
                return false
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
                if (!optSameI(removed, Some(ev))) {
                    return false
                }
            } else {
                if (!removed.isNone()) {
                    return false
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
            if (!optSameI(g, want)) {
                return false
            }
        } else if (op < 90) {
            let mark = rng.below(70)
            let inclusive = rng.below(10) < 5
            let b = m.backward(mark, inclusive: inclusive)
            let startIdx = sortedFindFloor(oracle, mark, inclusive)
            var okNav = true
            try {
                let n = b.next()
                if (startIdx < 0) {
                    if (!n.isNone()) {
                        okNav = false
                    }
                } else {
                    let (wk, wv) = oracle[startIdx]
                    if (n.isNone() || n.getOrThrow()[0] != wk || n.getOrThrow()[1] != wv) {
                        okNav = false
                    }
                }
            } catch (e: Exception) {
                okNav = false
            }
            if (!okNav) {
                return false
            }
        } else {
            let c = m.clone()
            c.add(999999, 1)
            if (c.size != oracle.size + 1) {
                return false
            }
        }
        if (m.size != oracle.size) {
            return false
        }
        if (i % 8 == 7) {
            var okBack = m.size == oracle.size
            var j = 0
            try {
                if (oracle.size > 0) {
                    let (lk, lv) = oracle[oracle.size - 1]
                    let b = m.backward(lk, inclusive: true)
                    while (j < oracle.size) {
                        let n = b.next()
                        let rIdx = oracle.size - 1 - j
                        let (wk, wv) = oracle[rIdx]
                        if (n.isNone() || n.getOrThrow()[0] != wk || n.getOrThrow()[1] != wv) {
                            okBack = false
                            break
                        }
                        j += 1
                    }
                    if (okBack && !b.next().isNone()) {
                        okBack = false
                    }
                } else {
                    let b = m.backward(0, inclusive: true)
                    if (!b.next().isNone()) {
                        okBack = false
                    }
                }
            } catch (e: Exception) {
                okBack = false
            }
            if (!okBack) {
                return false
            }
            var okCross = true
            try {
                let fwdKeys = ArrayList<Int64>()
                for (kv in m) { fwdKeys.add(kv[0]) }
                var bwKeys = ArrayList<Int64>()
                if (oracle.size > 0) {
                    let (lk, _) = oracle[oracle.size - 1]
                    let b = m.backward(lk, inclusive: true)
                    while (true) {
                        let n = b.next()
                        if (n.isNone()) { break }
                        bwKeys.add(n.getOrThrow()[0])
                    }
                }
                if (fwdKeys.size != bwKeys.size) {
                    okCross = false
                } else {
                    for (t in 0..fwdKeys.size) {
                        if (fwdKeys[t] != bwKeys[fwdKeys.size - 1 - t]) {
                            okCross = false
                            break
                        }
                    }
                }
            } catch (e: Exception) {
                okCross = false
            }
            if (!okCross) {
                return false
            }
        }
    }
    return true
}

@Test
class TestTreemapBackwardDiff {
    @TestCase
    func backwardDiffSeed1(): Unit {
        @Expect(runBackwardOps(1, 300), true)
    }

    @TestCase
    func backwardDiffSeed7(): Unit {
        @Expect(runBackwardOps(7, 300), true)
    }

    @TestCase
    func backwardDiffSeed13(): Unit {
        @Expect(runBackwardOps(13, 300), true)
    }
}
