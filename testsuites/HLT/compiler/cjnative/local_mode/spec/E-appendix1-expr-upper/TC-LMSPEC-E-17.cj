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
// ASSERT: scan PASS-E-17

// TC-LMSPEC-E-17: Type-pattern binding follows the selector (external to @local?, internal to @local!)
// Intent: For `case y: C`, y takes type C with the pattern mode rule: an external @local! selector binds y as @local? (an @local? slot accepts it), an internal @local! selector binds y as @local! (an @local! parameter accepts it). A regression in either arm turns this case red.
// Steps:
//   1. Declare: the type-pattern binding mode law; the body runs both arms and compares results.
//   2. Trigger: armExternal(p: C @ local!) binds q: C @local? = match (p) { case y: C => y } and returns q.v (expect 7); armInternal() binds q: C @local! = match (x) { case y: C => y } over internal x and passes it to sink(c: C @local!) (expect 7).
//   3. Assert: the run prints PASS-E-17 exactly when r1 == 7 and r2 == 7.

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

func sink(c: C @ local!): Int64 { return c.v }

func armExternal(p: C @ local!): Int64 {
    let q: C @ local? = match (p) { case y: C => y }
    return q.v
}

func armInternal(): Int64 {
    let x: C @ local! = C() @ local!
    let q: C @ local! = match (x) { case y: C => y }
    return sink(q)
}

main(): Int64 {
    let r1 = armExternal(C() @ local!)
    let r2 = armInternal()
    if (r1 == 7 && r2 == 7) {
        println("PASS-E-17")
    } else {
        println("BAD-E-17")
    }
    return 0
}
