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
// ASSERT: scan PASS-E-13

// TC-LMSPEC-E-13: An if value reads as the LUB of both branch tail modes
// Intent: When an if expression's value is read, its mode is the least upper bound of the two branch tails: LUB(internal @local!, ~local) = @local?, so the if value binds to an @local? slot. A regression that infers @local! or @~local for the whole if turns this case red.
// Steps:
//   1. Declare: whole-if mode = branch-tail LUB; the body binds the if value to an @local? slot and reads it.
//   2. Trigger: x: C @local! = C() @local!; r = if (argsFlag()) { x } else { C() } with argsFlag() = true; q: C @local? = r.
//   3. Assert: the run prints PASS-E-13 exactly when q.v >= 1.

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

main(): Int64 {
    let x: C @ local! = C() @ local!
    let flag = argsFlag()
    let r = if (flag) { x } else { C() }
    let q: C @ local? = r
    if (q.v >= 1) {
        println("PASS-E-13")
    } else {
        println("BAD-E-13")
    }
    return 0
}

func argsFlag(): Bool {
    return true
}
