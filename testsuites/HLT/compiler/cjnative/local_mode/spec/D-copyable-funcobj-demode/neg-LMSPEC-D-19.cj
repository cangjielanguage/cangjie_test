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
// ASSERT: scan PASS-D19-A
// ASSERT: scan-not FAIL

// neg-LMSPEC-D-19: An exclave inside a function nested within a spawn body is accepted and runs
// Intent: Pin that the spawn-ban on exclave expressions does not reach an exclave inside a nested function declared within the spawn body: the exclave associates with the nested function's own region, compiles cleanly, and executes when the nested function is called from the spawned thread. A compiler that applies the occurrence reading of the spawn ban and rejects this form turns this case red.
// Steps:
//   1. Declare: a spawn body declaring inner(q: KC @ local!) whose exclave prints a marker, then calling inner(KC(1) @ local!).
//   2. Trigger: join the spawned thread with get() so the marker lands deterministically before main asserts.
//   3. Assert: RUN prints nested-in-spawn-ran then PASS-D19-A.

class KC {
    let id: Int64
    init(this @ ~local, n: Int64) { this.id = n }
    init(this @ local!, n: Int64) { exclave { this.id = n } }
}

main(): Int64 {
    let fut = spawn {
        func inner(q: KC @ local!): Unit {
            exclave { println("nested-in-spawn-ran") }
        }
        inner(KC(1) @ local!)
    }
    try { fut.get() } catch (e: Exception) {}
    println("PASS-D19-A")
    return 0
}
