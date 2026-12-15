// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler -O0 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
8
*/
// EXEC: %compiler -O2 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
8
*/
// EXEC: %compiler -O2 -g %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
8
*/

// Regression for cangjie_compiler #1788: initialize the lifted local
// constant before the global variable whose initializer reads it via holder.
var vt = holder()

const K = 7

func holder(): (Int64) -> Int64 {
    const C = { x: Int64 => x + K }
    return C
}

main(): Int64 {
    println(vt(1))
    return 0
}
