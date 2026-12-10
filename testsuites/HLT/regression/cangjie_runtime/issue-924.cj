/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// ASSERT: scan rounds=20000 false-clears=0 root-alive=true

// TC-WEAKREF-FALSECLEAR-001: a static-root-reachable referent keeps its WeakRef readable across GC cycles
// Spec: std.ref WeakRef - value reads Some exactly while the referent is alive; gc(heavy) may
//   force WeakRef processing but must never clear the WeakRef of a still-reachable referent.
// Intent: pins one behavior - a live object whose only strong path is a static root slot never
//   loses its EAGER WeakRef across GC cycles. A regression that false-clears the WeakRef of a
//   reachable referent at the WeakRef processing layer turns the printed line into
//   rounds=N false-clears=1 (N below 20000) and fails the scan.
// Steps:
//   1. Declare: static slots strongRoot and staleWeak are the only strong paths to the referent;
//      weakAlive() reads staleWeak.value; churnSlot receives 256 escaping Payload allocations
//      per round so allocation-driven GC cycles actually run; the run prints exactly one line
//      rounds=<executed> false-clears=<count> root-alive=<bool>.
//   2. Trigger: for 20000 rounds bind a fresh Payload with a runtime-written id under the static
//      root, wrap it in WeakRef<Payload>(obj, CleanupPolicy.EAGER), push 256 churn Payloads
//      through churnSlot, call gc(heavy) twice, and stop at the first round whose WeakRef reads
//      None.
//   3. Assert: scan pins the full-loop verdict rounds=20000 false-clears=0 root-alive=true;
//      root-alive=true re-reads the current referent id through the static slot, proving the
//      referent stayed strongly reachable, so a failing scan pins a false clear and not a dead
//      referent.

import std.ref.*
import std.runtime.*

class Payload {
    var id: Int64 = 0
    init() {}
}

// Static slots: the only strong paths to the referent under test.
var strongRoot: ?Payload = None
var staleWeak: ?WeakRef<Payload> = None

// Overwritten each inner iteration: every stored Payload escapes to the heap and
// the previous value becomes collectable garbage, so real GC cycles run.
var churnSlot: ?Payload = None

const ROUNDS: Int64 = 20000
const CHURN: Int64 = 256

func weakAlive(): Bool {
    match (staleWeak) {
        case Some(w) => w.value.isSome()
        case None => false
    }
}

main(): Unit {
    var roundsRun: Int64 = 0
    var falseClears: Int64 = 0
    for (i in 0..ROUNDS) {
        let obj = Payload()
        obj.id = i                // runtime-written id guards against constant folding
        strongRoot = Some(obj)    // past this line the local obj is dead; the static slot is the only strong path
        staleWeak = Some(WeakRef<Payload>(obj, CleanupPolicy.EAGER))
        for (k in 0..CHURN) {
            let g = Payload()
            g.id = k
            churnSlot = Some(g)
        }
        gc(heavy: true)
        gc(heavy: true)
        roundsRun += 1
        if (!weakAlive()) {
            falseClears += 1
            break
        }
    }
    let rootAlive = match (strongRoot) {
        case Some(o) => o.id == roundsRun - 1
        case None => false
    }
    println("rounds=${roundsRun} false-clears=${falseClears} root-alive=${rootAlive}")
}
