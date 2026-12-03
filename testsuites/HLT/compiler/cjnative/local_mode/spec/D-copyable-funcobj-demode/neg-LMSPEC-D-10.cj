/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan a top-level function can only have '@~local' mode

// neg-LMSPEC-D-10: A top-level function with a @ local? descriptor is rejected
// Intent: Pin that a top-level function must have @ ~local mode, so an explicit @ local? descriptor
// fails semantic checking; acceptance turns this case red.
// Steps:
//   1. Declare: top-level @ local? func topf(): Int64.
//   2. Trigger: the top-level declaration itself, compiled.
//   3. Assert: compile must fail, scan "a top-level function can only have '@~local' mode".

@ local? func topf(): Int64 { 1 }

main(): Int64 {
    println(topf())
    0
}
