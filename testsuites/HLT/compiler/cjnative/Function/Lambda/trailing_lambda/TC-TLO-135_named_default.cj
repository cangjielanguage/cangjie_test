/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output | compare %f
// ASSERT: scan -1 6 3

// TC-TLO-135: Named default three forms
// Intent: Pin the three supply forms of a named default param fn!: ?F = None do not interfere: omitted gives the default None, trailing overrides, named fn: {...} overrides. Wrong supply in any form fails the case.
// Steps:
//   1. Declare: d(fn!: ?(Int64)->Int64 = None) — unwrap Some(g), call g(3), else -1.
//   2. Trigger: d() (expect -1, default), d { i => i * 2 } (expect 6, trailing overrides), d(fn: { i => i }) (expect 3, named overrides).
//   3. Assert: scan "-1 6 3".

func d(fn!: ?(Int64)->Int64 = None): Int64 {
    if (let Some(g) <- fn) { g(3) } else { -1 }
}
main() {
    let r1 = d()
    let r2 = d { i => i * 2 }
    let r3 = d(fn: { i => i })
    println("${r1} ${r2} ${r3}")
}
