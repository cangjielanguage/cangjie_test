/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan lambda with @local! function type

// neg-LMSPEC-D-08: Creating a function object annotated @ local! is rejected
// Intent: Pin that no function object may have local! mode, even one capturing nothing, so let h: (() -> Int64) @ local! = { => 1 } fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: h: (() -> Int64) @ local! bound to a capture-free lambda.
//   2. Trigger: the binding itself, compiled.
//   3. Assert: compile must fail, scan "lambda with @local! function type".

main(): Int64 {
    let h: (() -> Int64) @ local! = { => 1 }
    println(h())
    0
}
