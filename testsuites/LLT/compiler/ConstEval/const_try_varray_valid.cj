// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler -O0 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
20,40
*/
// EXEC: %compiler -O2 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
20,40
*/
// EXEC: %compiler -O2 -g %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
20,40
*/

const func read(i: Int64, j: Int64): Int64 {
    let values: VArray<VArray<Int64, $2>, $2> = [[10, 20], [30, 40]]
    try {
        values[i][j]
    } catch (e: Exception) {
        0
    }
}
const first = read(0, 1)
const last = read(1, 1)
main() {
    println("${first},${last}")
}
