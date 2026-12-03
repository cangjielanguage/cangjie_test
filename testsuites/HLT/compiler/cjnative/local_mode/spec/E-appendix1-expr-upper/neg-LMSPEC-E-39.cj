/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan cannot capture @local! variable

// neg-LMSPEC-E-39: A spawn body capturing a non-Copyable @local! local variable is rejected
// Intent: A spawn body may not reference a non-Copyable @local! variable declared outside the body (a cross-thread escape breaks the region protocol); capturing x: C @local! must be rejected. A regression that accepts the capture turns this case red.
// Steps:
//   1. Declare: the spawn capture ban over non-Copyable @local! locals.
//   2. Trigger: let x: C @local! = C() @local!; let fut = spawn { let _ = x.v; 1 }; fut.get().
//   3. Assert: compile-time rejection anchored on `cannot capture @local! variable` (compile stage).

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

main(): Int64 {
    let x: C @ local! = C() @ local!
    let fut = spawn { let _ = x.v; 1 }
    return fut.get()
}
