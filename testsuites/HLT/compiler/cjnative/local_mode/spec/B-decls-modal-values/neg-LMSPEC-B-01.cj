/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan got modal type 'Int64 @local!'
// ASSERT: scan got modal type 'Int64 @local?'

// neg-LMSPEC-B-01: Top-level let with local! or local? annotation is rejected
// Intent: Pin that a top-level variable may carry only ~local, so top-level let bindings annotated local! and local? both fail to compile; acceptance turns this case red.
// Steps:
//   1. Declare: top-level let g2: Int64 @ local! and let g3: Int64 @ local?.
//   2. Trigger: the top-level declarations themselves, compiled together.
//   3. Assert: compile must fail, scan "got modal type 'Int64 @local!'" and scan "got modal type 'Int64 @local?'" — one diagnostic per degree.

let g2: Int64 @ local! = 1
let g3: Int64 @ local? = 1

main(): Int64 {
    println("${g2}${g3}")
    0
}
