/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */


// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f 2>&1 | compare %f
// ASSERT: scan unexpected modal type here

// gc-issue-1337-catch-modal-annotation: a modal type annotation on a catch pattern is rejected
// Modal types may not annotate a catch pattern, so catch (e: MyEx @ ~local) must fail compilation.
// Failure signal: if the catch pattern position stops checking for modal types again, the catch
// compiles and this case turns red.
// Steps:
//   1. Declare: main throwing MyEx() and catching it with catch (e: MyEx @ ~local).
//   2. Trigger: compile the file.
//   3. Assert: compilation fails with "unexpected modal type here" (compile stage); mapped to the EXEC-PIPE-1 scan line.
class MyEx <: Exception {
    public init() { super() }
}
main(): Int64 {
    try {
        throw MyEx()
    } catch (e: MyEx @ ~local) {
        println("caught")
    }
    0
}
