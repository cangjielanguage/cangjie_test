/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */


// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f 2>&1 | compare %f
// ASSERT: scan cannot return expression of internal @local! mode

// gc-issue-1300-nested-lambda-internal-return: a nested lambda returning a newborn internal @local! value out of an exclave body is rejected
// The exclave block inside f governs the local region of f only; a lambda defined inside it is an
// ordinary scope, so the lambda returning z = C() @ local! (born internal) must be rejected, since
// the lambda could be called anywhere and hand out an internal local! value. Failure signal: if the
// exclave context starts legitimizing nested lambda returns again, the file compiles and this case
// turns red.
// Steps:
//   1. Declare: func f(p: C @ local!) whose exclave body defines lam returning the newborn internal z.
//   2. Trigger: compile the file.
//   3. Assert: compilation fails with "cannot return expression of internal @local! mode" (compile stage); mapped to the EXEC-PIPE-1 scan line.
class C { var v: Int64 = 0; init(this @ local!) { exclave { } } }

func f(p: C @ local!): () -> C @ local! {
    exclave { // this exclave governs the local region of f only; lam-defined local! z must not escape
        let w = p.v
        let lam = { => 
            // exclave { // only this inner exclave would legitimize the escape
                let z = C() @ local!
                return z
            // }
        }
        return lam
    }
}

main(): Int64 {
    let g = f(C() @ local!)
    return 0
}
