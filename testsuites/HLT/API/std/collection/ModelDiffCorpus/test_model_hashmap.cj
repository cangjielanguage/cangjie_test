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
class TestModelDiffHashMap {
    @TestCase
    func randomAndHeavyOpsAgainstHashMapOracle(): Unit {

    var totalBad = 0
    for (seed in 1..31) {
        let rng = ModelRng(seed)
        let m = HashMap<Int64, Int64>()
        let oracle = HashMap<Int64, Int64>()
        var bad = 0
        var first = ""
        var counter = 0
        for (i in 0..400) {
            counter += 1
            let op = rng.below(100)
            if (op < 45) {
                let k = rng.below(60)
                let v = counter
                let old = m.add(k, v)
                let expected = oracle.get(k)
                if (!optSameI(old, expected) && first == "") {
                    first = "seed=${seed} i=${i} add ${k} old-mismatch"
                }
                if (!optSameI(old, expected)) {
                    bad += 1
                }
                oracle.add(k, v)
            } else if (op < 65) {
                var k = rng.below(60)
                if (oracle.size > 0 && rng.below(10) < 7) {
                    let arr = oracle.toArray()
                    let (ek, _) = arr[rng.below(arr.size)]
                    k = ek
                }
                let removed = m.remove(k)
                let expected = oracle.remove(k)
                if (!optSameI(removed, expected) && first == "") {
                    first = "seed=${seed} i=${i} remove ${k} mismatch"
                }
                if (!optSameI(removed, expected)) {
                    bad += 1
                }
            } else if (op < 80) {
                let k = rng.below(60)
                if (!optSameI(m.get(k), oracle.get(k)) && first == "") {
                    first = "seed=${seed} i=${i} get ${k} mismatch"
                }
                if (!optSameI(m.get(k), oracle.get(k))) {
                    bad += 1
                }
                if (m.contains(k) != oracle.contains(k) && first == "") {
                    first = "seed=${seed} i=${i} contains ${k} mismatch"
                }
                if (m.contains(k) != oracle.contains(k)) {
                    bad += 1
                }
            } else if (op < 90) {
                let k = rng.below(60)
                let ev = m.entryView(k)
                if (oracle.contains(k)) {
                    if (ev.value.getOrThrow() != oracle.get(k).getOrThrow() && first == "") {
                        first = "seed=${seed} i=${i} entryview ${k} value-mismatch"
                    }
                    if (ev.value.getOrThrow() != oracle.get(k).getOrThrow()) {
                        bad += 1
                    }
                    let nv = i + 1
                    ev.value = Some(nv)
                    oracle.add(k, nv)
                } else {
                    if (!ev.value.isNone() && first == "") {
                        first = "seed=${seed} i=${i} entryview ${k} should-be-none"
                    }
                    if (!ev.value.isNone()) {
                        bad += 1
                    }
                }
            } else if (op < 96) {
                let c = m.clone()
                c.add(999999, 1)
                if (c.size != oracle.size + 1 && first == "") {
                    first = "seed=${seed} i=${i} clone-size ${c.size} want ${oracle.size + 1}"
                }
                if (c.size != oracle.size + 1) {
                    bad += 1
                }
            } else {
                m.clear()
                oracle.clear()
            }
            if (m.size != oracle.size && first == "") {
                first = "seed=${seed} i=${i} op=${op} size ${m.size} vs ${oracle.size}"
            }
            if (m.size != oracle.size) {
                bad += 1
            }
            if (i % 8 == 7) {
                var okIter = m.size == oracle.size
                try {
                    for (kv in m) {
                        let (k, v) = kv
                        let ov = oracle.get(k)
                        if (ov.isNone() || ov.getOrThrow() != v) {
                            okIter = false
                            break
                        }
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
    let rngH = ModelRng(777)
    let mh = HashMap<Int64, Int64>()
    let oh = HashMap<Int64, Int64>()
    var badH = 0
    for (i in 0..3000) {
        let k = rngH.below(500)
        if (rngH.below(10) < 6) {
            mh.add(k, i)
            oh.add(k, i)
        } else {
            let rv = mh.remove(k)
            let ev = oh.remove(k)
            if (!optSameI(rv, ev)) {
                badH += 1
            }
        }
        if (mh.size != oh.size) {
            badH += 1
        }
    }
    var finalOk = mh.size == oh.size
    for (kv in mh) {
        let (k, v) = kv
        let ov = oh.get(k)
        if (ov.isNone() || ov.getOrThrow() != v) {
            finalOk = false
        }
    }
    if (!finalOk) {
        badH += 1
    }
    @Expect(badH, 0)
    @Expect(totalBad, 0)
    }
}
