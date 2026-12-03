/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f  2>&1 | compare %f
// ASSERT: scan no matching constructor

// neg-LMSPEC-C-13: Explicit @ local! construction without a local! constructor is rejected
// Intent: Pin that the explicit-mode call Q(1) @ local! requires a local! constructor to exist — with only a ~local constructor the call fails to compile; the explicit mode silently downgraded turns this case red.
// Steps:
//   1. Declare: class Q with only init(this @ ~local, t: Int64).
//   2. Trigger: let y: Q @local! = Q(1) @ local!.
//   3. Assert: compile must fail, scan "no matching constructor".

class Q {
    var v: Int64
    init(this @ ~local, t: Int64) { this.v = t }
}

main(): Int64 {
    let y: Q @local! = Q(1) @ local!
    println("y.v=${y.v}")
    0
}
