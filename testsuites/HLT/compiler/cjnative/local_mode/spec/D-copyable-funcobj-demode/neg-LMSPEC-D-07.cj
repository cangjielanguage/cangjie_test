/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan cannot capture @local! variable

// neg-LMSPEC-D-07: A lambda capturing a local! variable is rejected
// Intent: Pin that a lambda body must not reference a non-Copyable local!-mode local — the capture would break the region discipline — so an unlabeled lambda over x: String @ local! fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: f() holding x: String @ local! and an unlabeled lambda referencing x.
//   2. Trigger: the capture inside the lambda, compiled.
//   3. Assert: compile must fail, scan "cannot capture @local! variable".

func f(): String @ ~local {
    let x: String @ local! = "abc"
    let y: String @ ~local = "hi"
    let f2 = { =>
        let _ = x   // ERROR: captures local! x
        y
    }
    return f2()
}

main(): Int64 { 0 }
