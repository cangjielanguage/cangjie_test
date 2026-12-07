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
// ASSERT: scan PASS-C23-A
// ASSERT: scan-not FAIL

// TC-LMSPEC-C-23: A function with a non-Copyable local! return type qualifies for an exclave body without any qualifying parameter
// Intent: Pin that exclave association's first leg — a return type that does not implement Copyable and has mode local?/local! — suffices, so func rbox(): Bx @local! { exclave { ... } } compiles and runs; rejection (e.g. demanding a local! parameter as well) turns the case red.
// Steps:
//   1. Declare: rbox(): Bx @local! with exclave building and returning Bx(5); assertion by the returned field value.
//   2. Trigger: rbox() from main.
//   3. Assert: scan PASS-C23-A; scan-not FAIL — r.v==5.

class Bx {
    var v: Int64
    init(this @ ~local, t: Int64) { this.v = t }
    init(this @ local!, t: Int64) { exclave { this.v = t } }
}

func rbox(): Bx @local! {
    exclave {
        let b: Bx @local! = Bx(5) @ local!
        b
    }
}

main(): Int64 {
    let r: Bx @local! = rbox()
    if (r.v == 5) {
        println("PASS-C23-A")
        return 0
    }
    println("FAIL-C23-A v=${r.v}")
    return 1
}
