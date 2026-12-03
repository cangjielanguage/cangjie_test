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
// ASSERT: scan PASS-E-16

// TC-LMSPEC-E-16: Binding patterns cover all four selector-mode arms in one program
// Intent: A match binding y takes the mode dictated by the selector: @~local selector binds @~local, @local? selector binds @local?, internal @local! selector binds @local!, external @local! selector degrades to @local?. All four arms are exercised in one program; a regression in any arm turns this case red.
// Steps:
//   1. Declare: the binding-pattern four-arm mode law; the body runs four functions and compares each result.
//   2. Trigger: armTilde(c: C @~local) binds q: C @~local via match (expect v=1); armQuest(c: C @local?) binds q: C @local? (expect v=1); armInternal() binds the match over internal x: C @local! and passes it to sink(c: C @local!) (expect 7); armExternal(p: C @local!) binds q: C @local? and reads q.v (expect 7).
//   3. Assert: the run prints PASS-E-16 exactly when r1==1, r2==1, r3==7 and r4==7.

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

func sink(c: C @ local!): Int64 { return c.v }

func armTilde(c: C @ ~local): Int64 {
    let q: C @ ~local = match (c) { case y => y }
    return q.v
}

func armQuest(c: C @ local?): Int64 {
    let q: C @ local? = match (c) { case y => y }
    return q.v
}

func armInternal(): Int64 {
    let x: C @ local! = C() @ local!
    let b = match (x) { case y => y }
    return sink(b)
}

func armExternal(p: C @ local!): Int64 {
    let q: C @ local? = match (p) { case y => y }
    return q.v
}

main(): Int64 {
    let r1 = armTilde(C())
    let r2 = armQuest(C())
    let r3 = armInternal()
    let r4 = armExternal(C() @ local!)
    if (r1 == 1 && r2 == 1 && r3 == 7 && r4 == 7) {
        println("PASS-E-16")
    } else {
        println("BAD-E-16")
    }
    return 0
}
