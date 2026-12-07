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
// ASSERT: scan PASS_D16_BINDING_PATTERN

// TC-LMSPEC-D-16: Binding-pattern mode law — matching an external local! binds local?, matching an internal local! binds local!
// Intent: Pin that a wildcard binding pattern over an external local! parameter yields a local?-mode variable, while over an internal local! local it yields a local!-mode variable, proven single-variable in each direction by the annotated consumer slot; rejection of either face turns the case red.
// Steps:
//   1. Declare: f(p: KC @ local!) matching p and binding y consumed as KC @ local?; main matching internal xi and binding y2 consumed as KC @ local!; assertion by both results.
//   2. Trigger: r1 = f(k) with k: KC @ local!; r2 from match (xi) with w2: KC @ local! = y2.
//   3. Assert: scan PASS_D16_BINDING_PATTERN — r1==11 and r2==22.

class KC {
    let id: Int64
    init(this @ ~local, n: Int64) { this.id = n }
    init(this @ local!, n: Int64) { exclave { this.id = n } }
}

func f(p: KC @ local!): Int64 {     // p is an external local! (a parameter)
    match (p) {
        case y =>                    // matching an external local! binds y as KC @ local?
            let w: KC @ local? = y   // the local? slot proves y is not internal local!
            w.id
    }
}

main(): Int64 {
    let k: KC @ local! = KC(11) @ local!
    let r1 = f(k)
    let xi: KC @ local! = KC(22) @ local!   // internal local!
    let r2: Int64 = match (xi) {
        case y2 =>                   // an internal value binds y2 as KC @ local!
            let w2: KC @ local! = y2
            w2.id
    }
    if (r1 == 11 && r2 == 22) {
        println("PASS_D16_BINDING_PATTERN")
    } else {
        println("FAIL_D16 ${r1} ${r2}")
    }
    0
}

/* SCAN
PASS_D16_BINDING_PATTERN
*/
