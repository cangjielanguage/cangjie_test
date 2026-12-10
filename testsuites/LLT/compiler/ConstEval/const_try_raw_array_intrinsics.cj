// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler --experimental --enable-local-mode -O0 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
true,true,true
*/
// EXEC: %compiler --experimental --enable-local-mode -O2 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
true,true,true
*/
// EXEC: %compiler --experimental --enable-local-mode -O2 -g %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
true,true,true
*/

package std.core.bchir_try_raw_array

import std.core.{intrinsicRefEqRawArray, rawArrayAllocate}

// Use raw arrays directly so no unavailable Array constructor can interrupt
// constant interpretation before the reference-equality intrinsic is reached.
@ConstSafe
const func allocateAndCompare(size: Int64): Bool {
    try {
        let first = rawArrayAllocate<Int64>(size)
        let second = rawArrayAllocate<Int64>(size)
        intrinsicRefEqRawArray<Int64>(first, first) && !intrinsicRefEqRawArray<Int64>(first, second)
    } catch (_: Exception) {
        false
    }
}

const empty = allocateAndCompare(0)
const singleton = allocateAndCompare(1)
const several = allocateAndCompare(7)

main() { println("${empty},${singleton},${several}") }
