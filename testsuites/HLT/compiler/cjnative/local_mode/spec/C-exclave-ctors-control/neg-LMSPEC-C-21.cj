/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f  2>&1 | compare %f
// ASSERT: scan cannot jump out of an exclave expression

// neg-LMSPEC-C-21: A break inside an exclave bound to a loop outside the block is rejected
// Intent: Pin that a break appearing inside an exclave must bind to a loop within the same exclave block — a break whose associated while sits outside fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: global goOn flag, breakOut(a: W @local!) with while (goOn) outside and exclave { break } inside the loop body (the non-modal global loop condition keeps the case single-variable).
//   2. Trigger: the exclave-wrapped break itself, compiled.
//   3. Assert: compile must fail, scan "cannot jump out of an exclave expression" — the cross-block jump must be diagnosed.
// Note: the rejection diagnostic is the generic sema_jump_out_of_exclave text and does not name "break".

var goOn: Bool = true

class W {
    var n: Int64
    init(this @ ~local) { this.n = 0 }
    init(this @ local!, t: Int64) { exclave { this.n = t } }
}

func breakOut(a: W @local!): Unit {
    while (goOn) {
        exclave {
            break
        }
    }
}

main(): Int64 {
    let a: W @local! = W(1) @ local!
    breakOut(a)
    0
}
