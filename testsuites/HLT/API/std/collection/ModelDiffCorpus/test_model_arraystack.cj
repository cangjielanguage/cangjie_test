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

func runArrayStackDiff(seed: Int64, ops: Int64): Bool {
    let rng = ModelRng(seed)
    let st = ArrayStack<Int64>()
    let oracle = ArrayList<Int64>()
    var counter = 0
    for (i in 0..ops) {
        counter += 1
        let op = rng.below(100)
        if (op < 40) {
            let v = counter
            st.add(v)
            oracle.add(v)
        } else if (op < 65) {
            let v = st.remove()
            if (oracle.size > 0) {
                let ev = oracle.remove(at: oracle.size - 1)
                if (v.isNone() || v.getOrThrow() != ev) {
                    return false
                }
            } else {
                if (v.isSome()) {
                    return false
                }
            }
        } else if (op < 72) {
            let _ = st.reserve(rng.below(50))
        } else {
            var cnt = 0
            for (x in st) { cnt += 1 }
            if (cnt != st.size) {
                return false
            }
            if (oracle.size > 0) {
                let it = st.iterator()
                let f = it.next()
                if (f.isNone() || f.getOrThrow() != oracle[oracle.size - 1]) {
                    return false
                }
            }
        }
        if (st.size != oracle.size) {
            return false
        }
    }
    return true
}

@Test
class TestModelArrayStack {
    @TestCase
    func interleavedOpsMatchOracle(): Unit {
        var totalBad = 0
        for (seed in 1..21) {
            if (!runArrayStackDiff(seed, 300)) {
                totalBad += 1
            }
        }
        @Expect(totalBad, 0)
    }
}
