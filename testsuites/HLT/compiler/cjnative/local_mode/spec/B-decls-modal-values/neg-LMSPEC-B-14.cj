/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan cannot define a local function with @local! function type

// neg-LMSPEC-B-14: The @ local! function mode descriptor on a nested function is rejected
// Intent: Pin that @ local! is not an allowed function mode descriptor, so @ local! func f3() nested in g fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: g() declaring @ local! func f3().
//   2. Trigger: the nested declaration itself, compiled.
//   3. Assert: compile must fail, scan "cannot define a local function with @local! function type".

func g() {
    @ local! func f3() {
        println("bad")
    }
    f3()
}

main(): Int64 { g(); 0 }
