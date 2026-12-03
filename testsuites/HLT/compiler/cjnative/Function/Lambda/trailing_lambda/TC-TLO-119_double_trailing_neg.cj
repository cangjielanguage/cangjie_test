/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan trailing closure can only be used on function calls with function or variable names

// TC-TLO-119: Double trailing negative
// Intent: Pin that trailing only follows named entities — the second trailing lambda's callee is the first call's return value (not a named entity), rejected. Accepted = constraint loosened, failing the case.
// Steps:
//   1. Declare: two(f: F, g: F) with two params.
//   2. Trigger: two { i => i * 10 } { j => j * 100 } — two consecutive trailings.
//   3. Assert: scan "trailing closure can only be used on function calls with function or variable names".

func two(f: (Int64)->Int64, g: (Int64)->Int64): Int64 { f(1) + g(2) }
main() {
    let r = two { i => i * 10 } { j => j * 100 }
    println(r)
}
