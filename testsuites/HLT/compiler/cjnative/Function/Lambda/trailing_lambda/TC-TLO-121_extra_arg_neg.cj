/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan extra argument given for parameter list

// TC-TLO-121: Extra argument negative
// Intent: Pin the reporting stage order — the argument-count check fires before the trailing-legality check with the arity message. Message becomes the trailing-legality message = stage-order implementation changed, failing the case.
// Steps:
//   1. Declare: q(a: Int64).
//   2. Trigger: q(1) { i => i } — one param receiving two arguments.
//   3. Assert: scan "extra argument given for parameter list".

func q(a: Int64): Int64 { a }
main() {
    let r = q(1) { i => i }
    println(r)
}

/*
Overload note: either arm may serve what the other accepts
*/