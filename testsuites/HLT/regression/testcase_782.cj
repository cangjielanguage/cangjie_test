/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// Regression for https://gitcode.com/Cangjie/cangjie_compiler/issues/1497
// VArray<CFunc<...>, N>(repeat: lambda) used to trigger ICE 13.
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: scan size=3

main(): Int64 {
    let noop: CFunc<()->Unit> = {=> ()}
    let handlers = VArray<CFunc<()->Unit>, $3>(repeat:noop)
    println("size=${handlers.size}")
    0
}
