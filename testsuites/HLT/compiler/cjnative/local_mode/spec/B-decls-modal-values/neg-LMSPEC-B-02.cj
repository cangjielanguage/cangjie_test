/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan mismatched types

// neg-LMSPEC-B-02: A default-~local literal bound into a local! slot is rejected
// Intent: Pin that a literal with no inferable context takes ~local, and ~local is not a subtype of local!, so an unlabeled string fails to bind to String @ local!; acceptance turns this case red.
// Steps:
//   1. Declare: let w = "Goodbye" with no annotation.
//   2. Trigger: let t: String @ local! = w.
//   3. Assert: compile must fail, scan "mismatched types".

func f() {
    let w = "Goodbye"
    let t: String @ local! = w
    println(t)
}

main(): Int64 { f(); 0 }
