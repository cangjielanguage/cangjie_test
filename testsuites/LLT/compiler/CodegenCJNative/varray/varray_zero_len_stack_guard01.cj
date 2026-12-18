// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Regression for the stack overwrite of a zero-length VArray construction. The
// init loop for VArray<T, $0> was a do-while, so its body ran once even though
// the array has no elements: it stored one element into the zero-sized stack
// array. At -O0 the zero-sized array is not removed, and the 32-byte store of
// the 4-Int64 tuple lands on the neighbouring locals declared around it.
// The element type and the declaration order below are the shape reported in the
// issue; the layout dependence is why this case only runs at -O0, the level the
// overwrite was observed at. The layout-independent signals (init callback not
// called, -O1 and above still compiling) live in varray_zero_len_lambda01.cj and
// varray_zero_len_item01.cj.
// passThrough keeps the guards runtime values: with a plain "guardBefore != 6"
// the front end folds the comparison as unreachable and the check is lost.
// EXEC-PIPE: %compiler %cmp_opt -Woff unused -o %output %f
// RUN-EXEC-PIPE: %run %run_opt %output %run_args

func passThrough(value: Int64): Int64 {
    return value
}

main(): Int64 {
    var guardBefore: Int64 = 6
    var empty = VArray<(Int64, Int64, Int64, Int64), $0>(repeat: (999, 999, 999, 999))
    var guardAfter: Int64 = 666
    println("size=${empty.size}, guardBefore=${guardBefore}, guardAfter=${guardAfter}")
    if (guardBefore != passThrough(6)) {
        return 1
    }
    if (guardAfter != passThrough(666)) {
        return 2
    }
    return 0
}
