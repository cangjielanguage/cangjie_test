/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output | compare %f
// ASSERT: scan 103 10

// TC-TLO-147: Inner-scope shadowing × trailing resolution
// Intent: Pin scope priority in overload resolution — a same-name candidate shadowing the outer one in an inner scope wins for trailing; with shadowing lifted (top-level call) the outer candidate resumes. Resolution not following the scope switch fails the case.
// Steps:
//   1. Declare: top-level o(fn: ?(Int64)->Int64) (unwrap g(1) else -1); inner()'s local o(fn: (Int64)->Int64) (returns fn(2) + 100) shadowing the top level.
//   2. Trigger: trailing o { i => i + 1 } inside inner() (expect 103, inner F wins); direct trailing o { i => i * 10 } in main (expect 10, top-level ?F).
//   3. Assert: scan "103 10" — scope priority and exact priority act together.

func o(fn: ?(Int64)->Int64): Int64 {
    if (let Some(g) <- fn) { g(1) } else { -1 }
}
func inner() {
    func o(fn: (Int64)->Int64): Int64 {
        return fn(2) + 100
    }
    return o { i => i + 1 }
}
main() {
    let r1 = inner()
    let r2 = o { i => i * 10 }
    println("${r1} ${r2}")
}
