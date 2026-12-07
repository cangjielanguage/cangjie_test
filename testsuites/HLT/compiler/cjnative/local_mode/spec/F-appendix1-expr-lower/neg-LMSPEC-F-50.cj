/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan cannot assign internal @local! expression to expression

// neg-LMSPEC-F-50: A captured @local? variable rejects a @local! whole-assignment right side
// Intent: A captured @local? variable accepts only a ~local right-hand side; { => y = B() @local! }() must be rejected. A regression that accepts the modal right side into a captured variable turns this case red.
// Steps:
//   1. Declare: the captured-variable whole-assignment rule against a @local! right side.
//   2. Trigger: var y: B @local? = B(); { => y = B() @local! }().
//   3. Assert: compile-time rejection anchored on `cannot assign internal @local! expression to expression` (compile stage).
// Note: the rejection diagnostic is sema_bad_local_assignment "cannot assign internal @local! expression to expression of 'Struct-B @local?' type".

struct B { var v: Int64 = 0; init(this @ local!) { exclave { } } }
main(): Int64 {
    var y: B @local? = B()
    { => y = B() @local! }()
    println("OK")
    0
}

