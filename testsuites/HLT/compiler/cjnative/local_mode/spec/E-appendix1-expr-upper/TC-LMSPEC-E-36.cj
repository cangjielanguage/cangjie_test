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
// ASSERT: scan PASS-E-36

// TC-LMSPEC-E-36: A spawn body runs in a new region and the spawn expression is ~local
// Intent: A spawn expression starts a new region at body entry and its whole type is ~local: the result binds to a plain Future<Int64> annotation and the body executes concurrently. A regression that mis-types the spawn expression or fails to run the body turns this case red.
// Steps:
//   1. Declare: spawn body region entry and ~local result typing; the body prints from the spawned thread and fetches the future.
//   2. Trigger: fut: Future<Int64> = spawn { println("SPAWN-BODY-RAN"); 42 }; r = fut.get().
//   3. Assert: the run prints SPAWN-BODY-RAN (body proof) and PASS-E-36 exactly when r == 42.

main(): Int64 {
    let fut: Future<Int64> = spawn {
        println("SPAWN-BODY-RAN")
        42
    }
    let r = fut.get()
    if (r == 42) {
        println("PASS-E-36")
    } else {
        println("BAD-E-36")
    }
    return 0
}
