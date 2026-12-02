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

// neg-LMSPEC-F-49: An internal @local! variable rejects an external whole-assignment right side
// Intent: For a @local! slot with internal x, only an internal right-hand side is accepted; x = b with external parameter b must be rejected. A regression that accepts the cross-category whole assignment turns this case red.
// Steps:
//   1. Declare: the internal-slot whole-assignment rule against an external right side.
//   2. Trigger: f(b: B @local!) declares var x: B @local! = B() @local! and performs x = b; main body empty.
//   3. Assert: compile-time rejection anchored on `cannot assign external @local! expression to expression of 'internal Struct-B @local!' type` (compile stage).

struct B { var v: Int64 = 0; init(this @ local!) { exclave { } } }
func f(b: B @local!) {
    var x: B @local! = B() @local!
    x = b
}
main(): Int64 { 0 }

