/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan found 'Class-KC @local?'

// neg-LMSPEC-D-15: A wildcard binding over an external local! consumed as internal local! is rejected
// Intent: Pin that matching an external local! expression yields a local?-mode bound variable — using it as an internal local! would be equivalent to assigning an external value to an internal slot — so w: KC @ local! = y fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: f(p: KC @ local!) matching p with case y => let w: KC @ local! = y.
//   2. Trigger: f(k) — the annotated consumer fires the check at compile time.
//   3. Assert: compile must fail, scan "found 'Class-KC @local?'".

class KC {
    let id: Int64
    init(this @ ~local, n: Int64) { this.id = n }
    init(this @ local!, n: Int64) { exclave { this.id = n } }
}

func f(p: KC @ local!): Int64 {
    match (p) {
        case y =>
            let w: KC @ local! = y   // y is KC @ local? and must not serve as internal local!
            w.id
    }
}

main(): Int64 {
    let k: KC @ local! = KC(11) @ local!
    println(f(k))
    0
}
