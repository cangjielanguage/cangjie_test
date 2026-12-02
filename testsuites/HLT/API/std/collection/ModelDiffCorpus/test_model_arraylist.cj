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

@Test
class TestModelDiffArrayList {
    @TestCase
    func randomOpsAgainstArrayListOracle(): Unit {
        var totalBad = 0
        for (seed in 1..31) {
            let rng = ModelRng(seed)
            let a = ArrayList<Int64>()
            let oracle = ArrayList<Int64>()
            var bad = 0
            var first = ""
            for (i in 0..400) {
                let op = rng.below(100)
                if (op < 40) {
                    let v = i + 1
                    a.add(v)
                    oracle.add(v)
                } else if (op < 55) {
                    let idx = rng.below(oracle.size + 1)
                    let v = i + 1
                    a.add(v, at: idx)
                    oracle.add(v, at: idx)
                } else if (op < 70) {
                    if (oracle.size > 0) {
                        let idx = rng.below(oracle.size)
                        let rv = a.remove(at: idx)
                        let ev = oracle.remove(at: idx)
                        if (rv != ev) {
                            bad += 1
                            if (first == "") {
                                first = "seed=${seed} i=${i} remove-at ${idx} got ${rv} want ${ev}"
                            }
                        }
                    }
                } else if (op < 80) {
                    if (oracle.size > 0) {
                        let idx = rng.below(oracle.size)
                        let v = i + 1
                        a[idx] = v
                        oracle[idx] = v
                    }
                } else if (op < 90) {
                    if (oracle.size > 0) {
                        let idx = rng.below(oracle.size)
                        if (a.get(idx).getOrThrow() != oracle[idx]) {
                            bad += 1
                            if (first == "") {
                                first = "seed=${seed} i=${i} get ${idx} mismatch"
                            }
                        }
                    }
                } else if (op < 95) {
                    if (oracle.size >= 2) {
                        let s0 = rng.below(oracle.size)
                        let e0 = s0 + rng.below(oracle.size - s0 + 1)
                        a.remove(s0..e0)
                        let keep = ArrayList<Int64>()
                        for (idx in 0..oracle.size) {
                            if (idx < s0 || idx >= e0) {
                                keep.add(oracle[idx])
                            }
                        }
                        oracle.remove(0..oracle.size)
                        for (v in keep) {
                            oracle.add(v)
                        }
                    }
                } else {
                    let c = a.clone()
                    c.add(999999)
                    if (c.size != oracle.size + 1) {
                        bad += 1
                        if (first == "") {
                            first = "seed=${seed} i=${i} clone-size ${c.size}"
                        }
                    }
                }
                if (a.size != oracle.size) {
                    bad += 1
                    if (first == "") {
                        first = "seed=${seed} i=${i} op=${op} size ${a.size} vs ${oracle.size}"
                    }
                }
                if (i % 8 == 7) {
                    var okIter = a.size == oracle.size
                    var j = 0
                    try {
                        let it = a.iterator()
                        while (j < oracle.size) {
                            let n = it.next()
                            if (n.isNone() || n.getOrThrow() != oracle[j]) {
                                okIter = false
                                break
                            }
                            j += 1
                        }
                        if (okIter && !it.next().isNone()) {
                            okIter = false
                        }
                    } catch (e: Exception) {
                        okIter = false
                    }
                    if (!okIter) {
                        bad += 1
                        if (first == "") {
                            first = "seed=${seed} i=${i} iterate mismatch"
                        }
                    }
                }
            }
            if (bad > 0) {
                totalBad += bad
                println("model-arraylist seed=${seed} bad=${bad} first=${first}")
            }
        }
        @Expect(totalBad, 0)
    }
}
