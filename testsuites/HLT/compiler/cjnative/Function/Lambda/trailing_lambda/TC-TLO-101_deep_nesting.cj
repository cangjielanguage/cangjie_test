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
// ASSERT: scan 4 6 3

// TC-TLO-101: 3/5/10-layer deep nested Option trailing
// Intent: Pin that the judgment strips Option layer by layer without missing deep layers, and wrapping is exact at every layer. Any layer missing or extra collapses the unwrap to -1 and fails the case.
// Steps:
//   1. Declare: d3/d5/d10 with ???/?????/10-layer wrapped (Int64)->Int64 params; bodies nest if-let Some(...) per layer count, unwrap g and call g(3), else -1.
//   2. Trigger: trailing d3 { i => i + 1 } (expect 4), d5 { i => i * 2 } (expect 6), d10 { i => i * 1 } (expect 3).
//   3. Assert: scan "4 6 3" — all unwrap branches hit, layer counts exact.

func d3(cb: ???(Int64)->Int64): Int64 {
    if (let Some(Some(Some(g))) <- cb) { g(3) } else { -1 }
}
func d5(cb: ?????(Int64)->Int64): Int64 {
    if (let Some(Some(Some(Some(Some(g))))) <- cb) { g(3) } else { -1 }
}
func d10(cb: ??????????(Int64)->Int64): Int64 {
    if (let Some(Some(Some(Some(Some(Some(Some(Some(Some(Some(g)))))))))) <- cb) { g(3) } else { -1 }
}
main() {
    let r1 = d3 { i => i + 1 }
    let r2 = d5 { i => i * 2 }
    let r3 = d10 { i => i * 1 }
    println("${r1} ${r2} ${r3}")
}
