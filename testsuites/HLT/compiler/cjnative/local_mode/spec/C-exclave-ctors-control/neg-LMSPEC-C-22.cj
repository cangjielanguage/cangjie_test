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

// neg-LMSPEC-C-22: A continue inside an exclave bound to a loop outside the block is rejected
// Intent: Pin that continue follows the same association rule as break — a continue whose associated loop sits outside the exclave fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: continueOut(a: W @local!) with a counting while loop (i < 3) outside and exclave { continue } inside the body (if accepted the counter terminates the loop, so no hang).
//   2. Trigger: the exclave-wrapped continue itself, compiled.
//   3. Assert: compile must fail, scan "cannot jump out of an exclave expression" — the cross-block jump must be diagnosed.
// Note: the rejection diagnostic does not name "continue".

class W {
    var n: Int64
    init(this @ ~local) { this.n = 0 }
    init(this @ local!, t: Int64) { exclave { this.n = t } }
}

func continueOut(a: W @local!): Unit {
    var i: Int64 = 0
    while (i < 3) {
        i = i + 1
        exclave {
            continue
        }
    }
}

main(): Int64 {
    let a: W @local! = W(1) @ local!
    continueOut(a)
    0
}
