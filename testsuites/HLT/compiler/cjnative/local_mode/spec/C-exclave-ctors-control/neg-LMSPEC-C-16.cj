/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f  2>&1 | compare %f
// ASSERT: scan whole body of @local! constructor must be in exclave

// neg-LMSPEC-C-16: Statements before the exclave in a local! constructor body are rejected
// Intent: Pin that the exclave must be the first expression of the body — a let statement preceding the exclave breaks the start-with rule and fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: class W with init(this @ local!, t: Int64) holding let q = 1 before its exclave.
//   2. Trigger: the constructor declaration itself, compiled.
//   3. Assert: compile must fail, scan "whole body of @local! constructor must be in exclave".

class W {
    var n: Int64
    init(this @ ~local) { this.n = 0 }
    init(this @ local!, t: Int64) {
        let q = 1
        exclave {
            this.n = t
        }
    }
}

main(): Int64 {
    let w: W @local! = W(1) @ local!
    println("w.n=${w.n}")
    0
}
