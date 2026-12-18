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
// ASSERT: scan par_passed=false

// TC-UTC-013: parallel iterations cancel cleanly on first failure
// Intent: Pin that a withState scenario dispatching 5000 parallel iterations exits the process cleanly with passed=false once the injected verify budget runs out mid-flight — in-flight iterations finish but their results are dropped and no worker hangs; a hang or an unclean exit means the cancellation contract broke.
// Spec: stress_testing.md section 4 (parallel iterations, cancelled flag)
// Steps:
//   1. Declare: a shared AtomicInt64 verify-call counter captured outside the builder; the verify passes until the counter reaches 100, then fails permanently; the printed verdict is the assertion surface and the clean process exit is the liveness proof.
//   2. Trigger: run a 5000-iteration withState scenario (parallel dispatch is the default for typed state).
//   3. Assert: scan "par_passed=false" — the run failed and returned; the framework's own command timeout bounds any hang.

import std.sync.*
import stdx.unittest.concurrent.*

class C {
    let a = AtomicInt64(0)
}

main() {
    let calls = AtomicInt64(0)
    let par = scenario("parallel_cancel").iterations(5000)
        .withState { => C() }
        .actor { c => c.a.fetchAdd(1) }
        .actor { c => c.a.fetchAdd(1) }
        .verify { _ => calls.fetchAdd(1) < 100 }
        .build().run()
    println("par_passed=${par.passed} iters=${par.iterationsExecuted}")
}
