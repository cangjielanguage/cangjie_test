/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan ambiguous match for function call
// ASSERT: scan-not trailing lambda cannot be used

// TC-TLO-140: Generic-layer × concrete-type reverse crossover ambiguity
// Intent: Pin the coverage boundary of the priority rules — generic ?(T)->T vs concrete ??(Int64)->Int64 with trailing: generic holds the layer advantage, concrete holds the type advantage; both rules pull opposite with no cross-dimension rule, so the compiler reports overload ambiguity without adjudicating. Silently adjudicated or reported as the trailing-legality message fails the case.
// Steps:
//   1. Declare: q1<T>(fn: ?(T)->T) (returns 10) and q1(fn: ??(Int64)->Int64) (double unwrap g(1) else -2) coexisting.
//   2. Trigger: trailing q1 { i => i + 1 } — must not compile.
//   3. Assert: scan "ambiguous match for function call"; scan-not "trailing lambda cannot be used".

func q1<T>(fn: ?(T)->T): Int64 { 10 }
func q1(fn: ??(Int64)->Int64): Int64 { if (let Some(Some(g)) <- fn) { g(1) } else { -2 } }
main() {
    let r1 = q1 { i => i + 1 }
    println(r1)
}
