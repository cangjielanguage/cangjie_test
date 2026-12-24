/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// DESC: Regression for https://gitcode.com/Cangjie/cangjie_compiler/issues/1481.
// Compile-time evaluation of multi-dimensional VArray indexing used to crash
// the compiler when an outer index is out of bounds (unchecked host vector
// access in InterpretVArrayGet, ICE at every optimization level). It must
// fail with a diagnostic instead: 'array index is out of bounds' under -O2+,
// and 'an exception was thrown while evaluating constant' under -O0.
// (O2) EXEC-1: %compiler %cmp_opt %f -o %output 2>&1
// (O2) ASSERT: scan array index is out of bounds
// (!O2) EXEC-1: %compiler %cmp_opt %f -o %output 2>&1
// (!O2) ASSERT: scan an exception was thrown while evaluating constant

const func oob2(i: Int64): Int64 {
    let a: VArray<VArray<Int64, $2>, $2> = [[1, 2], [3, 4]]
    return a[i][0]
}

const Z = oob2(-1)

main() {
    println(Z)
}
