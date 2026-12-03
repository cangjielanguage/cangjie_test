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
// ASSERT: scan 10 3 9

// TC-TLO-125: Named args + trailing mixing
// Intent: Pin mixed binding — with named args and trailing coexisting, trailing still binds the LAST param and named args match by name; reordering is limited to named args among themselves. Trailing not on the last param or named args matched positionally fails the case.
// Steps:
//   1. Declare: g(a!: Int64, fn!: ?F), f2(a: Int64, fn: ?F), g3(a!: Int64, b!: Int64, fn!: ?F).
//   2. Trigger: ordered named g(a: 1) { i => i * 10 } (expect 10); positional f2(2) { i => i + 1 } (expect 3); reordered g3(b: 2, a: 1) { i => i * 3 } — a/b matched by name (1+2), trailing still on the last param fn (expect 9).
//   3. Assert: scan "10 3 9".

func g(a!: Int64, fn!: ?(Int64)->Int64): Int64 {
    if (let Some(gg) <- fn) { gg(a) } else { -1 }
}
func g3(a!: Int64, b!: Int64, fn!: ?(Int64)->Int64): Int64 {
    if (let Some(gg) <- fn) { gg(a + b) } else { -1 }
}
func f2(a: Int64, fn: ?(Int64)->Int64): Int64 {
    if (let Some(gg) <- fn) { gg(a) } else { -1 }
}
main() {
    let r1 = g(a: 1) { i => i * 10 }
    let r2 = f2(2) { i => i + 1 }
    let r3 = g3(b: 2, a: 1) { i => i * 3 }
    println("${r1} ${r2} ${r3}")
}
