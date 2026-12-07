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

func runListDiff(seed: Int64): Bool {
    let rng = ModelRng(seed)
    let al = ArrayList<Int64>()
    let ll = LinkedList<Int64>()
    let oracle = ArrayList<Int64>()
    var counter = 0
    for (i in 0..400) {
        counter += 1
        let op = rng.below(100)
        if (op < 40) {
            let v = counter
            al.add(v)
            ll.addLast(v)
            oracle.add(v)
        } else if (op < 55) {
            let v = counter
            let idx = rng.below(oracle.size + 1)
            al.add(v, at: idx)
            if (idx == 0) {
                ll.addFirst(v)
            } else if (idx == oracle.size) {
                ll.addLast(v)
            } else {
                let _ = ll.addBefore(ll.nodeAt(idx).getOrThrow(), v)
            }
            oracle.add(v, at: idx)
        } else if (op < 75) {
            if (oracle.size > 0) {
                let idx = rng.below(oracle.size)
                let ea = al.remove(at: idx)
                var el = Option<Int64>.None
                if (idx == 0) {
                    el = ll.removeFirst()
                } else if (idx == oracle.size - 1) {
                    el = ll.removeLast()
                } else {
                    el = Some(ll.remove(ll.nodeAt(idx).getOrThrow()))
                }
                let eo = oracle.remove(at: idx)
                if (ea != eo || el.getOrThrow() != eo) {
                    return false
                }
            }
        } else if (op < 80) {
            al.clear()
            ll.clear()
            oracle.clear()
        }
        if (al.size != oracle.size || ll.size != oracle.size) {
            return false
        }
        if (i % 8 == 7) {
            var j = 0
            let itA = al.iterator()
            let itL = ll.iterator()
            while (true) {
                let na = itA.next()
                let nl = itL.next()
                if (j >= oracle.size) {
                    if (!na.isNone() || !nl.isNone()) {
                        return false
                    }
                    break
                }
                if (na.isNone() || nl.isNone() || na.getOrThrow() != oracle[j] || nl.getOrThrow() != oracle[j]) {
                    return false
                }
                j += 1
            }
        }
    }
    return true
}

@Test
class TestDiffListAlVsLl {
    @TestCase
    func diffListSeed1(): Unit {
        @Expect(runListDiff(1), true)
    }

    @TestCase
    func diffListSeed7(): Unit {
        @Expect(runListDiff(7), true)
    }

    @TestCase
    func diffListSeed13(): Unit {
        @Expect(runListDiff(13), true)
    }
}
