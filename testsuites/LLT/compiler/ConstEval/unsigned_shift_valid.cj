// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler -O0 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
-9223372036854775808:-1:1:1
-9223372036854775808:-1:1:-9223372036854775808
*/
// EXEC: %compiler -O2 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
-9223372036854775808:-1:1:1
-9223372036854775808:-1:1:-9223372036854775808
*/
// EXEC: %compiler -O2 -g %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
-9223372036854775808:-1:1:1
-9223372036854775808:-1:1:-9223372036854775808
*/

const func left(n: UInt64): Int64 { 1i64 << n }
const func right(n: UInt64): Int64 { -9223372036854775808i64 >> n }
const func native(n: UIntNative): Int64 { 1i64 << n }
const func signedLeft(n: Int64): Int64 { 1i64 << n }
const func signedRight(n: Int64): Int64 { -9223372036854775808i64 >> n }
const A = left(63)
const B = right(63)
const C = left(0)
const D = native(0)
const E = signedLeft(63)
const F = signedRight(63)
const G = signedLeft(0)
const H = signedRight(0)
main() {
    println("${A}:${B}:${C}:${D}")
    println("${E}:${F}:${G}:${H}")
}
