/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan found 'Tuple<Class-C, Class-C>'

// neg-LMSPEC-E-05: A context-free tuple literal infers ~local and is rejected at an @local! slot
// Intent: With no mode-bearing context, a tuple literal of ~local elements infers ~local; binding it to an @local! slot must be rejected, and the found side of the diagnostic shows the bare type with no mode suffix, pinning the inference. A regression that infers a modal type for the unannotated tuple turns this case red.
// Steps:
//   1. Declare: default ~local inference for literals without unambiguous context.
//   2. Trigger: let t = (C(), C()); let q: (C, C) @local! = t.
//   3. Assert: compile-time rejection anchored on `found 'Tuple<Class-C, Class-C>'` (bare type, no modal suffix; compile stage).

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

main(): Int64 {
    let t = (C(), C())
    let q: (C, C) @ local! = t
    return 0
}
