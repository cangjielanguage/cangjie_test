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
class TestModelDiffHashSet {
    @TestCase
    func randomOpsAgainstHashSetOracle(): Unit {

    var totalBad = 0
    for (seed in 1..31) {
        let rng = ModelRng(seed)
        let s = HashSet<Int64>()
        let oracle = HashMap<Int64, Bool>()
        var bad = 0
        var first = ""
        for (i in 0..400) {
            let op = rng.below(100)
            if (op < 45) {
                let k = rng.below(60)
                let added = s.add(k)
                let expected = !oracle.contains(k)
                if (added != expected && first == "") {
                    first = "seed=${seed} i=${i} add ${k} ret ${added} want ${expected}"
                }
                if (added != expected) {
                    bad += 1
                }
                oracle.add(k, true)
            } else if (op < 70) {
                var k = rng.below(60)
                if (oracle.size > 0 && rng.below(10) < 7) {
                    let arr = oracle.toArray()
                    let (ek, _) = arr[rng.below(arr.size)]
                    k = ek
                }
                let removed = s.remove(k)
                let expected = oracle.contains(k)
                if (removed != expected && first == "") {
                    first = "seed=${seed} i=${i} remove ${k} ret ${removed} want ${expected}"
                }
                if (removed != expected) {
                    bad += 1
                }
                let _ = oracle.remove(k)
            } else if (op < 85) {
                let k = rng.below(60)
                if (s.contains(k) != oracle.contains(k) && first == "") {
                    first = "seed=${seed} i=${i} contains ${k} mismatch"
                }
                if (s.contains(k) != oracle.contains(k)) {
                    bad += 1
                }
            } else if (op < 92) {
                let victims = ArrayList<Int64>()
                for (n in 0..3) {
                    victims.add(rng.below(60))
                }
                s.remove(all: victims)
                for (v in victims) {
                    let _ = oracle.remove(v)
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
                try {
                    for (v in s) {
                        if (!oracle.contains(v)) {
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
    @Expect(totalBad, 0)
    }
}
