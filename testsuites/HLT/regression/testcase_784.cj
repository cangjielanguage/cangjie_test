/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// Regression for https://gitcode.com/Cangjie/cangjie_compiler/issues/1498
// VArray<CFunc<...>, N>(repeat: foreign func) used to trigger ICE 13.
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: scan res 3 5

foreign func labs(x: Int64): Int64

main(): Int64 {
    let va = VArray<CFunc<(Int64) -> Int64>, $2>(repeat: labs)
    unsafe { println("res ${va[0](3)} ${va[1](-5)}") }
    0
}
