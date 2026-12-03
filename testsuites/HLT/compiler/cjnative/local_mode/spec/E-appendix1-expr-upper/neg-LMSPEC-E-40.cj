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

// neg-LMSPEC-E-40: A spawn body capturing an external @local! parameter is rejected
// Intent: The capture ban covers any variable declared outside the body, parameters included: capturing an external @local! parameter p must be rejected. A regression that drops the parameter arm of the ban turns this case red.
// Steps:
//   1. Declare: the spawn capture ban extended to parameters, external @local! face.
//   2. Trigger: probe(p: C @ local!) builds fut = spawn { let _ = p.v; 1 } and returns fut.get(); main calls probe(C() @ local!).
//   3. Assert: compile-time rejection anchored on `cannot capture @local! variable` (compile stage).

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

func probe(p: C @ local!): Int64 {
    let fut = spawn { let _ = p.v; 1 }
    return fut.get()
}

main(): Int64 {
    return probe(C() @ local!)
}
