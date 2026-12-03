/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan cannot assign to this subscript expression

// neg-LMSPEC-B-09: Subscript assignment through a local? array alias is rejected
// Intent: Pin that subscript assignment on a local?-mode array is forbidden — otherwise a local! object would escape through the alias into a ~local array — so ys[0] = x on an Array @ local? fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: f(p: Array<String> @ ~local) holding xs: Array<String> @ local!, ys: Array<String> @ local? = p, x: String @ local? = xs[0].
//   2. Trigger: ys[0] = x inside f.
//   3. Assert: compile must fail, scan "cannot assign to this subscript expression".

func f(p: Array<String> @ ~local) {
    let xs: Array<String> @ local! = ["Hello"]
    let ys: Array<String> @ local? = p
    let x: String @ local? = xs[0]
    ys[0] = x
}

main(): Int64 { f(["a"]); 0 }
