/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan cannot assign external @local! expression to expression of 'internal Struct-B @local!' type

// neg-LMSPEC-F-17: An internal @local! VArray rejects an external element write
// Intent: For arr @ local! with non-Copyable T, an internal array accepts only an internal right-hand side; writing the external parameter b into inner.arr[0] must be rejected. A regression that accepts the cross-category write turns this case red.
// Steps:
//   1. Declare: the internal-array element write rule against an external right side.
//   2. Trigger: bad(w: W @local!, b: B @local!) builds inner = W([B() @local!, B() @local!]) @local! (internal) and performs inner.arr[0] = b; main body empty.
//   3. Assert: compile-time rejection anchored on `cannot assign external @local! expression to expression of 'internal Struct-B @local!' type` (compile stage).

struct B { var v: Int64 = 0; init(this @ local!) { exclave { } } }
class W {
    var arr: VArray<B, $2>
    init(this @ local!, a: VArray<B, $2> @ local!) {
        exclave { this.arr = a }
    }
}
func bad(w: W @local!, b: B @local!) {
    let inner = W([B() @local!, B() @local!]) @local!
    inner.arr[0] = b
}
main(): Int64 { 0 }

