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
// ASSERT: scan PASS-E-34

// TC-LMSPEC-E-34: An external operand's conversion result binds to an @local? slot
// Intent: For an external @local! Int64 parameter x, Float64(x) carries the operand's mode (external @local!), and the Copyable result binds to an @local? slot and returns. A regression that blocks the external-to-@local? binding turns this case red.
// Steps:
//   1. Declare: conversion result mode = operand mode with an external operand; the body binds the result to an @local? slot and returns it.
//   2. Trigger: probe(x: Int64 @ local!) binds q: Float64 @local? = Float64(x) and returns q; main calls probe(42).
//   3. Assert: the run prints PASS-E-34 exactly when the returned value == 42.0.

func probe(x: Int64 @ local!): Float64 {
    let q: Float64 @ local? = Float64(x)
    return q
}

main(): Int64 {
    let r = probe(42)
    if (r == 42.0) {
        println("PASS-E-34")
    } else {
        println("BAD-E-34")
    }
    return 0
}
