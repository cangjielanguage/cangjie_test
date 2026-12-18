/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %f -o %output --experimental --cj-pct
// RUN-EXEC-PIPE: %run_stdx %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: scan char_passed=true scheds=8 exhausted=true skipped=0
// ASSERT: scan off_passed=true scheds=8 exhausted=true skipped=0

// TC-UTC-044: Char sleep characterization does not shrink the explored class set
// Intent: Pin that the Treiber-stack shape explores the identical schedule class count and exhausts identically under sleepCharMode(Char) and sleepCharMode(Off) — the Char pruning must be lossless; the two modes differing means the characterization dropped behavior classes. The sleepSkipped count reads 0 in both modes on this implementation and is pinned as such.
// Spec: PCT doc sleep characterization contract (Char prunes without losing classes)
// Steps:
//   1. Declare: a Treiber-stack state (atomic head with -1 as the empty sentinel) with 4 push and 4 pop operations per actor via actorWithOps, each operation sleeping one millisecond so timer decisions enter every schedule; the printed verdict-plus-counter lines are the assertion surface.
//   2. Trigger: run 500 schedules in DPOR mode under Char, then under Off.
//   3. Assert: scan "char_passed=true scheds=8 exhausted=true skipped=0" and "off_passed=true scheds=8 exhausted=true skipped=0" — identical class sets, no pruning loss.

import std.collection.ArrayList
import std.sync.*
import stdx.unittest.concurrent.*

class Treiber {
    let head = AtomicInt64(-1)

    func push(v: Int64): Int64 {
        sleep(Duration.millisecond * 1)
        var ok = false
        while (!ok) {
            let cur = head.load()
            if (head.compareAndSwap(cur, v)) {
                ok = true
            }
        }
        return v
    }

    func pop(): Int64 {
        sleep(Duration.millisecond * 1)
        var got = -2
        while (got == -2) {
            let cur = head.load()
            if (cur < 0) {
                return -1
            }
            if (head.compareAndSwap(cur, -1)) {
                got = cur
            }
        }
        return got
    }
}

func pushOps(): ArrayList<Operation<Treiber>> {
    let ops = ArrayList<Operation<Treiber>>()
    for (i in 0..4) {
        ops.add(operation<Int64, Treiber>("push${i}") { st => st.push(i) })
    }
    return ops
}

func popOps(): ArrayList<Operation<Treiber>> {
    let ops = ArrayList<Operation<Treiber>>()
    for (i in 0..4) {
        ops.add(operation<Int64, Treiber>("pop${i}") { st => st.pop() })
    }
    return ops
}

main() {
    let ch = scenario("treiber_char").mode(DPOR).sleepCharMode(Char).iterations(500)
        .withState { => Treiber() }
        .actorWithOps(pushOps().toArray())
        .actorWithOps(popOps().toArray())
        .build().run()
    let dc = ch.dporReport.getOrThrow()
    println("char_passed=${ch.passed} scheds=${dc.schedulesExplored} exhausted=${dc.exhausted} skipped=${dc.sleepSkippedRuns}")

    let of = scenario("treiber_off").mode(DPOR).sleepCharMode(Off).iterations(500)
        .withState { => Treiber() }
        .actorWithOps(pushOps().toArray())
        .actorWithOps(popOps().toArray())
        .build().run()
    let dfo = of.dporReport.getOrThrow()
    println("off_passed=${of.passed} scheds=${dfo.schedulesExplored} exhausted=${dfo.exhausted} skipped=${dfo.sleepSkippedRuns}")
}
