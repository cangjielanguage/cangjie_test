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

// neg-LMSPEC-B-10: A local!-mode array element passed to a ~local parameter is rejected
// Intent: Pin that an element's mode derives from its container — xs[0] of an Array @ local! is local! — and local! is not a subtype of ~local, so take(xs[0]) with a ~local parameter fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: take(s: String @ ~local): Int64 and xs: Array<String> @ local! = ["Hello"].
//   2. Trigger: take(xs[0]).
//   3. Assert: compile must fail, scan "mismatched types".

func take(s: String @ ~local): Int64 { s.size }

main(): Int64 {
    let xs: Array<String> @ local! = ["Hello"]
    let n = take(xs[0])
    println(n)
    0
}
