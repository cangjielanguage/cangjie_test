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

// neg-LMSPEC-F-45: An internal @local! field rejects an external write
// Intent: For a @local! field with internal obj.field, only an internal right-hand side is accepted (category-match); writing the external parameter b into w.f must be rejected. A regression that accepts the cross-category field write turns this case red.
// Steps:
//   1. Declare: the internal-field write rule against an external right side.
//   2. Trigger: bad(b: B @local!) builds w = W(B() @local!) @local! (internal) and performs w.f = b; main body empty.
//   3. Assert: compile-time rejection anchored on `cannot assign external @local! expression to expression of 'internal Struct-B @local!' type` (compile stage).

struct B { var v: Int64 = 0; init(this @ local!) { exclave { } } }
class W {
    var f: B
    init(this @ local!, b: B @local!) { exclave { this.f = b } }
}
func bad(b: B @local!) {
    let w = W(B() @local!) @local!
    w.f = b
}
main(): Int64 { 0 }

