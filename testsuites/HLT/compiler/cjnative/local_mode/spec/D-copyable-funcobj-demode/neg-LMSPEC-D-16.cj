/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan exclave expression in try block

// neg-LMSPEC-D-16: An exclave expression inside a try body is rejected
// Intent: Pin that the try statement's body must not contain an exclave expression — the region would end before finally runs — so the direct form fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: f(p: KC @ local!) with try { exclave { println } } catch (e: Exception).
//   2. Trigger: the exclave inside the try body, compiled.
//   3. Assert: compile must fail, scan "exclave expression in try block".

class KC {
    let id: Int64
    init(this @ ~local, n: Int64) { this.id = n }
    init(this @ local!, n: Int64) { exclave { this.id = n } }
}

func f(p: KC @ local!): Unit {
    try {
        exclave { println("in-try-exclave") }   // illegal inside the try body
    } catch (e: Exception) {
        println("catch")
    }
}

main(): Int64 { 0 }
