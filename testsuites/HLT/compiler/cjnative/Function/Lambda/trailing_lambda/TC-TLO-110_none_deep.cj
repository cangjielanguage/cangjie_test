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
// ASSERT: scan -1

// TC-TLO-110: Explicit None to deep layer
// Intent: Pin that None is not wrapped — explicit None to a ??F param passes through directly; layer filling applies only to lambda arguments. None wrapped into Some(None) makes the unwrap yield a non-function value and fails the case.
// Steps:
//   1. Declare: h(cb: ??(Int64)->Int64) — double unwrap, call g(3), else -1.
//   2. Trigger: h(None).
//   3. Assert: scan -1.

func h(cb: ??(Int64)->Int64): Int64 {
    if (let Some(Some(g)) <- cb) { g(3) } else { -1 }
}
main() {
    let r = h(None)
    println(r)
}
