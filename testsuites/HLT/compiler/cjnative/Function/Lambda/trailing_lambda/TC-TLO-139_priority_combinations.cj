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
// ASSERT: scan 1002 12 22 -11 30 40 52 62

// TC-TLO-139: Priority-rule combination matrix, eight combos
// Intent: Pin resolution when multiple priority rules act together — (1) exact F + concrete ?F + generic ?(T)->T three candidates still picks exact F; (2) ?F/??F declaration-order flip still picks fewer-layer ?F; (3) Some arg with generic/concrete Option coexisting picks concrete; (4) None matching both ?F and ??F exactly picks fewer-layer ?F; (5) generic/concrete order flip still picks concrete; (6) generic 1-layer vs generic 2-layer picks fewer-layer generic; (7) concrete 1-layer vs generic 2-layer picks concrete; (8) concrete 2-layer vs generic 2-layer picks concrete. Any combo flipping fails the case.
// Steps:
//   1. Declare: p1 three overloads (F returns fn(1)+1000; concrete ?F unwraps g(1); generic ?(T)->T returns 10); p3 ??F first (-12), ?F last (g(1)+10); p4 generic first (10), concrete last (g(1)+20); p5 ?F -11 / ??F -12; p6 generic first 10 / concrete 30; p7 generic 1-layer 40 vs generic 2-layer -13; p8 concrete 1-layer g(1)+50 vs generic 2-layer -14; p9 concrete 2-layer g(1)+60 vs generic 2-layer -15.
//   2. Trigger: eight calls (six trailing, one Some, one None) with values joined.
//   3. Assert: scan "1002 12 22 -11 30 40 52 62" — each combo judged by its own marker value.

func p1(fn: (Int64)->Int64): Int64 { fn(1) + 1000 }
func p1(fn: ?(Int64)->Int64): Int64 { if (let Some(g) <- fn) { g(1) } else { -1 } }
func p1<T>(fn: ?(T)->T): Int64 { 10 }
func p3(fn: ??(Int64)->Int64): Int64 { -12 }
func p3(fn: ?(Int64)->Int64): Int64 { if (let Some(g) <- fn) { g(1) + 10 } else { -1 } }
func p4<T>(fn: ?(T)->T): Int64 { 10 }
func p4(fn: ?(Int64)->Int64): Int64 { if (let Some(g) <- fn) { g(1) + 20 } else { -1 } }
func p5(fn: ?(Int64)->Int64): Int64 { -11 }
func p5(fn: ??(Int64)->Int64): Int64 { -12 }
func p6<T>(fn: ?(T)->T): Int64 { 10 }
func p6(fn: ?(Int64)->Int64): Int64 { 30 }
func p7<T>(fn: ?(T)->T): Int64 { 40 }
func p7<T>(fn: ??(T)->T): Int64 { -13 }
func p8(fn: ?(Int64)->Int64): Int64 { if (let Some(g) <- fn) { g(1) + 50 } else { -1 } }
func p8<T>(fn: ??(T)->T): Int64 { -14 }
func p9(fn: ??(Int64)->Int64): Int64 { if (let Some(Some(g)) <- fn) { g(1) + 60 } else { -2 } }
func p9<T>(fn: ??(T)->T): Int64 { -15 }
main() {
    let r1 = p1 { i => i + 1 }
    let r3 = p3 { i => i + 1 }
    let r4 = p4(Some({ i => i + 1 }))
    let r5 = p5(None)
    let r6 = p6 { i => i + 1 }
    let r7 = p7 { i => i + 1 }
    let r8 = p8 { i => i + 1 }
    let r9 = p9 { i => i + 1 }
    println("${r1} ${r3} ${r4} ${r5} ${r6} ${r7} ${r8} ${r9}")
}
