/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan found 'Tuple<Struct-String, Struct-String> @local?'

// neg-LMSPEC-B-08: A tuple inferred local? bound into a local! slot is rejected
// Intent: Pin that the least-upper-bound inference for (local! x, ~local y) is local? and local? is not a subtype of local!, so binding that tuple to (String, String) @ local! fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: x: String @ local!, y: String @ ~local, a3 = (x, y).
//   2. Trigger: let wrong: (String, String) @ local! = a3.
//   3. Assert: compile must fail, scan "found 'Tuple<Struct-String, Struct-String> @local?'".

func f() {
    let x: String @ local! = "A"
    let y: String @ ~local = "B"
    let a3 = (x, y)
    let wrong: (String, String) @ local! = a3
    println(wrong[0])
}

main(): Int64 { f(); 0 }
