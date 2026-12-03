/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan cannot capture @local! variable 'bl' in @~local lambda

// neg-LMSPEC-F-52: A lambda capturing a @local! non-Copyable variable is rejected
// Intent: A lambda body must not capture a @local! non-Copyable variable; { => println(bl.v) } must be rejected naming bl. A regression that accepts the capture turns this case red.
// Steps:
//   1. Declare: the lambda capture ban over @local! non-Copyable variables.
//   2. Trigger: f(bl: B @local!) builds g = { => println("${bl.v}") } and calls g(); main body empty.
//   3. Assert: compile-time rejection anchored on `cannot capture @local! variable 'bl' in @~local lambda` (compile stage).

class B { var v: Int64 = 0 }
func f(bl: B @local!) {
    let g = { => println("${bl.v}") }
    g()
}
main(): Int64 { 0 }

