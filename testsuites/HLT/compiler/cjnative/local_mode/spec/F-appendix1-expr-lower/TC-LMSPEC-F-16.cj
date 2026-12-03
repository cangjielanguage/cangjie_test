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
// ASSERT: scan PASS-F-16

// TC-LMSPEC-F-16: An internal @local! VArray accepts an internal element write
// Intent: For arr @ local! with non-Copyable T, an internal array accepts an internal element write: w.arr[0] = B() @local! compiles with both sides internal. A regression that rejects the internal-to-internal write turns this case red.
// Steps:
//   1. Declare: the internal-array element write rule (internal left, internal right).
//   2. Trigger: w = W([B() @local!, B() @local!]) @local!; w.arr[0] = B() @local!.
//   3. Assert: the run prints PASS-F-16.

struct B { var v: Int64 = 0; init(this @ local!) { exclave { } } }
class W {
    var arr: VArray<B, $2>
    init(this @ local!, a: VArray<B, $2> @ local!) {
        exclave { this.arr = a }
    }
}
main(): Int64 {
    let w = W([B() @local!, B() @local!]) @local!
    w.arr[0] = B() @local!
    println("PASS-F-16")
    0
}

