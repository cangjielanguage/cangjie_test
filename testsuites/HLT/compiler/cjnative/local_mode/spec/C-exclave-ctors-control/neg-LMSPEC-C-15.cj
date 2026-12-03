/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f  2>&1 | compare %f
// ASSERT: scan whole body of @local? constructor must be in exclave

// neg-LMSPEC-C-15: A local? constructor body without the mandatory exclave is rejected
// Intent: Pin that a local? instance-mode constructor's body must likewise start with a mandatory exclave expression — init(this @ local?, t: Int64) { this.n = t } fails to compile; silent acceptance turns this case red.
// Steps:
//   1. Declare: class W with init(this @ local?, t: Int64) assigning this.n directly (no exclave).
//   2. Trigger: the constructor declaration itself, compiled.
//   3. Assert: compile must fail, scan "whole body of @local? constructor must be in exclave".

class W {
    var n: Int64
    init(this @ ~local) { this.n = 0 }
    init(this @ local?, t: Int64) { this.n = t }
}

main(): Int64 {
    let w: W @local? = W(1) @ local?
    println("w.n=${w.n}")
    0
}
