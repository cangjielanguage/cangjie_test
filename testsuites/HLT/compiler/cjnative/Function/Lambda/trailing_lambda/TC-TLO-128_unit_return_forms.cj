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
// ASSERT: scan hit-a
// ASSERT: scan hit-c
// ASSERT: scan 1 1 1

// TC-TLO-128: Unit-return trailing three shapes
// Intent: Pin return () insertion — Unit-return trailing lambdas are legal in all three shapes (arrow omitted / explicit => empty body / explicit => body), and callbacks actually run. Any shape rejected or callback skipped fails the case.
// Steps:
//   1. Declare: u(fn: ?()->Unit) — unwrap, call g(), return 1, else 0.
//   2. Trigger: u { println("hit-a") } (arrow omitted), u { => } (empty body), u { => println("hit-c") } (with body); print three values.
//   3. Assert: scan "hit-a", scan "hit-c", scan "1 1 1" — all three shapes receive and run the callback.

func u(fn: ?()->Unit): Int64 {
    if (let Some(g) <- fn) { g(); 1 } else { 0 }
}
main() {
    let r1 = u { println("hit-a") }
    let r2 = u { => }
    let r3 = u { => println("hit-c") }
    println("${r1} ${r2} ${r3}")
}
