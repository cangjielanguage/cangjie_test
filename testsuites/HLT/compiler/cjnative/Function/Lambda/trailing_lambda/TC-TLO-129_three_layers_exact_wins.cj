/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output | compare %f
// ASSERT: scan 1002 1002

// TC-TLO-129: F/?F/??F three-layer overloads — exact wins at any layer
// Intent: Pin that layer count creates no new ambiguity — with three layers coexisting, both trailing and paren forms pick exact F; pure layer nesting creates no new ambiguity. Either form ambiguous or wrong layer fails the case.
// Steps:
//   1. Declare: o(fn: F) returns fn(1)+1000; o(fn: ?F) unwraps g(1); o(fn: ??F) double-unwraps g(1).
//   2. Trigger: trailing o { i => i + 1 } and paren o({ i => i + 1 }), once each.
//   3. Assert: scan "1002 1002" — both forms pick the F version.

func o(fn: (Int64)->Int64): Int64 { fn(1) + 1000 }
func o(fn: ?(Int64)->Int64): Int64 { if (let Some(g) <- fn) { g(1) } else { -1 } }
func o(fn: ??(Int64)->Int64): Int64 { if (let Some(Some(g)) <- fn) { g(1) } else { -2 } }
main() {
    let r1 = o { i => i + 1 }
    let r2 = o({ i => i + 1 })
    println("${r1} ${r2}")
}
