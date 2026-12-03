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
// ASSERT: scan PASS-C22-A
// ASSERT: scan-not FAIL

// TC-LMSPEC-C-22: An exclave block's tail expression of internal local! mode returns into a local? slot by submode
// Intent: Pin that the tail expression's type must be a subtype of the return type — including the mode axis, so an internal local! tail value lands in a T @local? slot; rejection turns the case red.
// Steps:
//   1. Declare: tailQuest(sink: Bx @local!): Bx @local? with exclave { let x: Bx @local! = Bx(33) @ local!; x }; assertion by the returned field value.
//   2. Trigger: tailQuest(s) from main.
//   3. Assert: scan PASS-C22-A; scan-not FAIL — b.v==33.

class Bx {
    var v: Int64
    init(this @ ~local, t: Int64) { this.v = t }
    init(this @ local!, t: Int64) { exclave { this.v = t } }
}

func tailQuest(sink: Bx @local!): Bx @local? {
    exclave {
        let x: Bx @local! = Bx(33) @ local!
        x
    }
}

main(): Int64 {
    let s: Bx @local! = Bx(0) @ local!
    let b: Bx @local? = tailQuest(s)
    if (b.v == 33) {
        println("PASS-C22-A")
        return 0
    }
    println("FAIL-C22-A v=${b.v}")
    return 1
}
