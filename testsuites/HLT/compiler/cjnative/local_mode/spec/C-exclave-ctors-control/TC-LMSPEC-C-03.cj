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
// ASSERT: scan PASS-C03-A
// ASSERT: scan PASS-C03-B
// ASSERT: scan-not FAIL

// TC-LMSPEC-C-03: exclave returns values born inside the block at both local! and local? return types
// Intent: Pin that an exclave block's tail may carry a local! value born inside it to a T @local! return type and likewise to a T @local? return type (non-Copyable class), with field values intact; either slot rejected or a wrong value turns the case red.
// Steps:
//   1. Declare: Bx dual-mode, bangTail returning Bx @local! and questTail returning Bx @local?, each exclave-tail born inside; assertion by field reads.
//   2. Trigger: a: Bx @local! = bangTail(s) expecting a.v==11; b: Bx @local? = questTail(s) expecting b.v==22.
//   3. Assert: scan PASS-C03-A and PASS-C03-B; scan-not FAIL.

class Bx {
    var v: Int64
    init(this @ ~local, t: Int64) { this.v = t }
    init(this @ local!, t: Int64) { exclave { this.v = t } }
}

func bangTail(sink: Bx @local!): Bx @local! {
    exclave {
        let x: Bx @local! = Bx(11) @ local!
        x
    }
}

func questTail(sink: Bx @local!): Bx @local? {
    exclave {
        let x: Bx @local! = Bx(22) @ local!
        x
    }
}

main(): Int64 {
    let s: Bx @local! = Bx(0) @ local!
    let a: Bx @local! = bangTail(s)
    if (a.v == 11) {
        println("PASS-C03-A")
    } else {
        println("FAIL-C03-A a.v=${a.v}")
        return 1
    }
    let b: Bx @local? = questTail(s)
    if (b.v == 22) {
        println("PASS-C03-B")
        return 0
    }
    println("FAIL-C03-B b.v=${b.v}")
    return 1
}
