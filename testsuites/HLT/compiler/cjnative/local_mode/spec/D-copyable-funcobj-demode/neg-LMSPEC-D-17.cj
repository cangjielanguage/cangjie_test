/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan exclave expression in catch block

// neg-LMSPEC-D-17: An exclave expression inside a catch body is rejected
// Intent: Pin that the catch body is under the same exclave ban as the try body, so exclave inside catch (e: Exception) fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: f(p: KC @ local!) with try { println } catch (e: Exception) { exclave { println } }.
//   2. Trigger: the exclave inside the catch body, compiled.
//   3. Assert: compile must fail, scan "exclave expression in catch block".

class KC {
    let id: Int64
    init(this @ ~local, n: Int64) { this.id = n }
    init(this @ local!, n: Int64) { exclave { this.id = n } }
}

func f(p: KC @ local!): Unit {
    try {
        println("body")
    } catch (e: Exception) {
        exclave { println("in-catch-exclave") }   // illegal inside the catch body
    }
}

main(): Int64 { 0 }
