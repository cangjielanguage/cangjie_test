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

import std.unittest.*
import std.unittest.testmacro.*
import std.collection.*

class Rng {
    var s: UInt64
    init(seed: UInt64) { this.s = seed }
    func next(): UInt64 {
        s = s ^ (s << 13)
        s = s ^ (s >> 7)
        s = s ^ (s << 17)
        return s
    }
    func below(bound: Int64): Int64 {
        return Int64(next() % UInt64(bound))
    }
}

class Op {
    let kind: Int64
    let arg: Int64
    init(kind: Int64, arg: Int64) { this.kind = kind; this.arg = arg }
}

func applyModel(m: ArrayList<Int64>, op: Op): Unit {
    if (op.kind == 0) {
        let cut = if (op.arg > m.size) { m.size } else { op.arg }
        var removed: Int64 = 0
        while (removed < cut) {
            m.remove(0..1)
            removed += 1
        }
    }
    if (op.kind == 1) {
        while (m.size > op.arg) {
            m.remove((m.size - 1)..m.size)
        }
    }
    if (op.kind == 2) {
        let out = ArrayList<Int64>()
        var i: Int64 = 0
        for (v in m) {
            if (i % op.arg == 0) { out.add(v) }
            i += 1
        }
        m.clear()
        for (v in out) { m.add(v) }
    }
    if (op.kind == 3) {
        let out = ArrayList<Int64>()
        for (v in m) { out.add(v * 2 + 1) }
        m.clear()
        for (v in out) { m.add(v) }
    }
    if (op.kind == 4) {
        let out = ArrayList<Int64>()
        for (v in m) {
            if (v > op.arg) { out.add(v) }
        }
        m.clear()
        for (v in out) { m.add(v) }
    }
}

func drainStr(it0: Iterator<Int64>, ops: ArrayList<Op>): String {
    var it = it0
    for (op in ops) {
        if (op.kind == 0) { it = it.skip(op.arg) }
        if (op.kind == 1) { it = it.take(op.arg) }
        if (op.kind == 2) { it = it.step(op.arg) }
        if (op.kind == 3) { it = it.map({ v: Int64 => v * 2 + 1 }) }
        if (op.kind == 4) { let k = op.arg; it = it.filter({ v: Int64 => v > k }) }
    }
    return it.fold("", { acc, v => acc + "${v}," })
}

class FuzzState {
    var mismatch: Int64 = 0
    var firstChain: String = "?"
}

@Test
class TestIterChainFuzz {
    @TestCase
    func randomChainsMatchModel(): Unit {
        let rng = Rng(0x20261204u64)
        let src = Array<Int64>(20, { i => i })
        let st = FuzzState()
        for (trial in 0..300) {
            let depth = 2 + rng.below(3)
            let ops = ArrayList<Op>()
            var desc = ""
            for (d in 0..depth) {
                let kind = rng.below(5)
                let arg = if (kind == 2) { rng.below(5) + 1 } else { rng.below(6) }
                ops.add(Op(kind, arg))
                desc = desc + ".op${kind}(${arg})"
            }
            let real = drainStr(src.iterator(), ops)
            let model = ArrayList<Int64>()
            for (v in src) { model.add(v) }
            for (op in ops) {
                applyModel(model, op)
            }
            let modelStr = model.fold("", { acc, v => acc + "${v}," })
            if (real != modelStr) {
                st.mismatch += 1
                if (st.mismatch <= 1) { st.firstChain = "trial=${trial} ${desc} real=[${real}] model=[${modelStr}]" }
            }
        }
        @Expect(st.mismatch, 0)
    }
}
