/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f 2>&1 | compare %f
// ASSERT: scan cannot pass argument of external @local!

// gc-issue-1384-nested-default-outer-param-escape: a nested function default value may not consume an enclosing @local! parameter
// Intent: A nested function named-parameter default value q!: C @ local! = p, where p is the enclosing function @ local! parameter, must be rejected: the default expression hands an external @local! value to the nested callee outside the ordinary argument check. The program compiling turns this case red (the unguarded flow then aborts at runtime with a heap-object-references-local-object error).
// Steps:
//   1. Declare: class C with a this @ local! constructor; outer(p: C @ local!) declaring nested inner(q!: C @ local! = p) and calling inner().
//   2. Trigger: main builds c = C() @local! and calls outer(c).
//   3. Assert: compile-time rejection anchored on the external-argument diagnostic; the explicit spelling of the same flow, inner(q: p), is rejected with cannot pass argument of external @local! to @local! parameter, so the implicit default-value spelling must not be quieter.

class C {
    var x: Int64 = 1
    init(this @ local!) { exclave { x = 2 } }
}

func outer(p: C @ local!) {
    func inner(q!: C @ local! = p) {
        println("inner")
    }
    inner()
    println("outer-done")
}

main(): Int64 {
    let c = C() @local!
    outer(c)
    0
}
