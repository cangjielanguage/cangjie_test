// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler -O0 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
11,13,99,99
*/
// EXEC: %compiler -O2 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
11,13,99,99
*/
// EXEC: %compiler -O2 -g %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
11,13,99,99
*/

// A const function can also be called at runtime, where catch is supported.
const func read(i: Int64): Int64 {
    try {
        let values: VArray<Int64, $3> = [11, 12, 13]
        values[i]
    } catch (_: Exception) {
        99
    }
}
main() {
    var index = 0
    println("${read(index)},${read(index + 2)},${read(index + 3)},${read(index - 1)}")
}
