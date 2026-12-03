/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan found 'Struct-String @local!'

// neg-LMSPEC-G-28: Enum construction with an @local! argument into a @~local instance is rejected
// Intent: The constructed instance's mode m must be a supermode of all argument modes; a String @local! argument cannot construct E @ ~local because @~local is not a supermode of @local!. A regression that accepts the modal argument at the data-type parameter slot turns this case red.
// Steps:
//   1. Declare: the enum-instance supermode rule against an @local! argument.
//   2. Trigger: enum E { A(String) | B }; s: String @ local! = "hello"; let e: E @ ~local = E.A(s).
//   3. Assert: compile-time rejection anchored on `found 'Struct-String @local!'` (compile stage).

enum E {
    A(String) | B
}
main(): Int64 {
    let s: String @ local! = "hello"
    let e: E @ ~local = E.A(s)
    println("bad")
    0
}
