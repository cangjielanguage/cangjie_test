/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// Regression for https://gitcode.com/Cangjie/cangjie_compiler/issues/1496
// VArray<CFunc<...>, N>(repeat: foreign func) used to trigger ICE 13.
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: scan 5 7

foreign func abs(x: Int32): Int32

main(): Int64 {
    let a = VArray<CFunc<(Int32) -> Int32>, $2>(repeat: abs)
    unsafe { println("${a[0](-5)} ${a[1](-7)}") }
    0
}
