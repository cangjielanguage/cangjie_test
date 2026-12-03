/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// ASSERT: scan PASS-E-29

// TC-LMSPEC-E-29: Catch patterns: wildcard runs unbound, typed binding is a ~local variable
// Intent: A catch with pattern `_` executes without binding the exception, and a catch with pattern `e: Exception` binds e as a ~local variable that passes to a ~local parameter. A regression that mis-binds either form turns this case red.
// Steps:
//   1. Declare: the catch-pattern wildcard and typed-binding forms; the body accumulates a log from both.
//   2. Trigger: try { throw Exception("boom") } catch (_) { log += 1 }; try { throw Exception("bam") } catch (e: Exception) { sinkE(e) with sinkE(e: Exception); log += 10 }.
//   3. Assert: the run prints PASS-E-29 exactly when log == 11.

func sinkE(e: Exception): Unit { println("E-CAUGHT") }

main(): Int64 {
    var log: Int64 = 0
    try {
        throw Exception("boom")
    } catch (_) {
        log = log + 1
    }
    try {
        throw Exception("bam")
    } catch (e: Exception) {
        sinkE(e)
        log = log + 10
    }
    if (log == 11) {
        println("PASS-E-29")
    } else {
        println("BAD-E-29")
    }
    return 0
}
