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

@Test
class TestModelDiffLinkedList {
    @TestCase
    func randomOpsAgainstLinkedListOracle(): Unit {

    var totalBad = 0
    for (seed in 1..31) {
        let rng = ModelRng(seed)
        let l = LinkedList<Int64>()
        let oracle = ArrayList<Int64>()
        var bad = 0
        var first = ""
        var counter = 0
        for (i in 0..300) {
            counter += 1
            let op = rng.below(100)
            if (op < 30) {
                let v = counter
                l.addLast(v)
                oracle.add(v)
            } else if (op < 40) {
                let v = counter
                l.addFirst(v)
                oracle.add(v, at: 0)
            } else if (op < 50) {
                if (oracle.size > 0) {
                    let rf = l.removeFirst()
                    let ev = oracle.remove(at: 0)
                    if (!optSameI(rf, Some(ev)) && first == "") {
                        first = "seed=${seed} i=${i} removeFirst ${rf} want ${ev}"
                    }
                    if (!optSameI(rf, Some(ev))) {
                        bad += 1
                    }
                }
            } else if (op < 60) {
                if (oracle.size > 0) {
                    let rl = l.removeLast()
                    let idx = oracle.size - 1
                    let ev = oracle[idx]
                    let _ = oracle.remove(at: idx)
                    if (!optSameI(rl, Some(ev)) && first == "") {
                        first = "seed=${seed} i=${i} removeLast ${rl} want ${ev}"
                    }
                    if (!optSameI(rl, Some(ev))) {
                        bad += 1
                    }
                }
            } else if (op < 70) {
                if (oracle.size > 0) {
                    let idx = rng.below(oracle.size)
                    let n = l.nodeAt(idx).getOrThrow()
                    let rv = l.remove(n)
                    let ev = oracle.remove(at: idx)
                    if (rv != ev && first == "") {
                        first = "seed=${seed} i=${i} remove-node ${idx} got ${rv} want ${ev}"
                    }
                    if (rv != ev) {
                        bad += 1
                    }
                }
            } else if (op < 80) {
                if (oracle.size > 0) {
                    let idx = rng.below(oracle.size)
                    let v = counter
                    let n = l.nodeAt(idx).getOrThrow()
                    let _ = l.addBefore(n, v)
                    oracle.add(v, at: idx)
                }
            } else if (op < 90) {
                if (oracle.size > 0) {
                    let idx = rng.below(oracle.size)
                    let v = counter
                    let n = l.nodeAt(idx).getOrThrow()
                    let _ = l.addAfter(n, v)
                    oracle.add(v, at: idx + 1)
                }
            } else {
                if (oracle.size > 0) {
                    let idx = rng.below(oracle.size)
                    let n = l.nodeAt(idx)
                    if (n.isNone() && first == "") {
                        first = "seed=${seed} i=${i} nodeAt ${idx} none"
                    }
                    if (n.isNone()) {
                        bad += 1
                    }
                }
            }
            if (l.size != oracle.size && first == "") {
                first = "seed=${seed} i=${i} op=${op} size ${l.size} vs ${oracle.size}"
            }
            if (l.size != oracle.size) {
                bad += 1
            }
            if (i % 8 == 7) {
                var okIter = l.size == oracle.size
                var j = 0
                try {
                    let it = l.iterator()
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
                if (!okIter && first == "") {
                    first = "seed=${seed} i=${i} iterate mismatch"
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
