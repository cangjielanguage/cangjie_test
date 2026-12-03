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
// ASSERT: scan PASS-E-01

// TC-LMSPEC-E-01: Primitive literals accept all three mode annotation slots with default ~local
// Intent: The six kinds of primitive literals (numeric, Bool, Rune, Unit, String) are legal under @~local, @local? and @local! type-annotation slots, and an unannotated literal binding defaults to ~local. A regression that rejects any annotated primitive-literal slot or mis-infers the default turns this case red.
// Steps:
//   1. Declare: primitive-literal mode-annotation surface; the body self-checks every bound value.
//   2. Trigger: bind a: Int64 @~local = 3, b: Float64 @local? = 5.0, c: String @local! = "Hello", d: Bool @local! = true, e: Rune @local? = r'A', f: Unit @local! = (), h: Int64 @local! = 77, then let w = "Goodbye" unannotated and rebind g: String @~local = w; each must equal its literal.
//   3. Assert: the run prints PASS-E-01 exactly when a==3, b==5.0, c=="Hello", d, e==r'A', g=="Goodbye" and h==77 all hold (BAD-E-01 otherwise).

main(): Int64 {
    let a: Int64 @ ~local = 3
    let b: Float64 @ local? = 5.0
    let c: String @ local! = "Hello"
    let d: Bool @ local! = true
    let e: Rune @ local? = r'A'
    let f: Unit @ local! = ()
    let h: Int64 @ local! = 77
    let w = "Goodbye"
    let g: String @ ~local = w
    let ok = (a == 3) && (b == 5.0) && (c == "Hello") && d && (e == r'A') && (g == "Goodbye") && (h == 77)
    if (ok) {
        println("PASS-E-01")
    } else {
        println("BAD-E-01")
    }
    return 0
}
