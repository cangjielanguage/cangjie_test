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
// ASSERT: scan PASS-E-19

// TC-LMSPEC-E-19: Tuple-pattern element binding follows the tuple instance mode
// Intent: Elements bound from a tuple pattern take the tuple instance's mode: an internal @local! tuple binds its elements as @local! (an @local! parameter accepts them), an external @local! tuple parameter binds its elements as @local? (an @local? slot accepts them). A regression in either arm turns this case red.
// Steps:
//   1. Declare: the tuple-pattern element mode law; the body runs both arms and compares results.
//   2. Trigger: armInternal() builds tp: (C, C) @local! = (C() @local!, C() @local!) and returns sink(a) + sink(b) from case (a, b) (expect 14); armExternal(tp: (C, C) @local!) matches case (a, b) with q: C @local? = a and returns q.v (expect 7); main calls armExternal((C() @local!, C() @local!)).
//   3. Assert: the run prints PASS-E-19 exactly when r1 == 14 and r2 == 7.

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

func sink(c: C @ local!): Int64 { return c.v }

func armInternal(): Int64 {
    let tp: (C, C) @ local! = (C() @ local!, C() @ local!)
    match (tp) {
        case (a, b) => return sink(a) + sink(b)
    }
}

func armExternal(tp: (C, C) @ local!): Int64 {
    match (tp) {
        case (a, b) =>
            let q: C @ local? = a
            return q.v
    }
}

main(): Int64 {
    let r1 = armInternal()
    let r2 = armExternal((C() @ local!, C() @ local!))
    if (r1 == 14 && r2 == 7) {
        println("PASS-E-19")
    } else {
        println("BAD-E-19")
    }
    return 0
}
