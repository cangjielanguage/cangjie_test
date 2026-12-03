/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan unexpected modal type here

// neg-LMSPEC-F-33: A modal annotation on an is-target type is rejected
// Intent: The is target type must be a data type; a modal annotation (I @local!) is not legal at that position and must be rejected. A regression that silently accepts and strips the annotation turns this case red.
// Steps:
//   1. Declare: the data-type-only rule at the is-target type position.
//   2. Trigger: k = K(1) @local!; chk = k is I @local!.
//   3. Assert: compile-time rejection anchored on `unexpected modal type here` (compile stage).

interface I { }
class K <: I {
    let v: Int64
    init(this @ local!, x: Int64) { exclave { v = x } }
}
main(): Int64 {
    let k = K(1) @local!
    let chk = k is I @local!
    println("${chk}")
    0
}

