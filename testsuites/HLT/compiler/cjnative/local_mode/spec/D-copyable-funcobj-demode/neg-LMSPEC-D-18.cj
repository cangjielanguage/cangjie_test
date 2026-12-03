/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan exclave expression in spawn expr

// neg-LMSPEC-D-18: An exclave expression directly inside a spawn body is rejected
// Intent: Pin that a spawn body may keep running after the current function and its callers terminate, leaving no meaningful associated region — a direct exclave in the spawn body fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: f(p: KC @ local!) with spawn { exclave { println } }.
//   2. Trigger: the exclave inside the spawn body, compiled.
//   3. Assert: compile must fail, scan "exclave expression in spawn expr".

class KC {
    let id: Int64
    init(this @ ~local, n: Int64) { this.id = n }
    init(this @ local!, n: Int64) { exclave { this.id = n } }
}

func f(p: KC @ local!): Unit {
    spawn {
        exclave { println("spawn-exclave") }   // illegal inside the spawn body
    }
}

main(): Int64 { 0 }
