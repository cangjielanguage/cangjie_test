/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// Regression for https://gitcode.com/Cangjie/cangjie_compiler/issues/1501
// Newline between '$' and the length literal of VArray used to be rejected
// by the parser (false rejection).
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: scan 1

main(): Int64 {
    let a: VArray<Int64, $
        3> = [1, 2, 3]
    println(a[0])
    return 0
}
