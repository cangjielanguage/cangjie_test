/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan expected 'Class-L', found 'Class-L @local!'

// neg-LMSPEC-F-04: A demode field rejects a @local! right-hand side
// Intent: A demode field assignment accepts only a T @~local right-hand side regardless of the instance mode; assigning L(1) @local! to the demode field must be rejected. A regression that accepts the modal right side turns this case red.
// Steps:
//   1. Declare: the ~local-only rule for demode field assignment.
//   2. Trigger: w = W() @local!; w.d = L(1) @local!.
//   3. Assert: compile-time rejection anchored on `expected 'Class-L', found 'Class-L @local!'` (compile stage).

class L {
    let v: Int64
    init(this @ ~local, x: Int64) { v = x }
    init(this @ local!, x: Int64) { exclave { v = x } }
}
class W {
    demode var d: L
    init(this @ local!) { exclave { d = L(0) } }
}
main(): Int64 {
    let w = W() @local!
    w.d = L(1) @local!
    println("${w.d.v}")
    0
}

