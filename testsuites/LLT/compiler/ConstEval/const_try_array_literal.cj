// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler -O0 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
4,6,-2
*/
// EXEC: %compiler -O2 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
4,6,-2
*/
// EXEC: %compiler -O2 -g %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
4,6,-2
*/

// ConstSafe permits the interpreter to reach raw allocation and literal
// initialization. Ordinary const Array source is still rejected by Sema.
// The library Array constructor may subsequently fall back to runtime;
// the raw-array intrinsic cases separately check full constant evaluation.
package std.core.bchir_try_array

import std.core.arrayGetUnchecked

@ConstSafe
const func readLiteral(base: Int64, index: Int64): Int64 {
    try {
        let values = [base, base + 1, base + 2]
        arrayGetUnchecked<Int64>(values.rawptr, index) + 1
    } catch (_: Exception) {
        -1
    }
}

const first = readLiteral(3, 0)
const last = readLiteral(3, 2)
const negativeValue = readLiteral(-4, 1)

main() {
    println("${first},${last},${negativeValue}")
}
