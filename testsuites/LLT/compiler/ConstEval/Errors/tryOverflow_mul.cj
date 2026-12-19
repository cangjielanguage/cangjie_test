// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %cjc %compile_exe_opt %debugCHIROpt -O0 %n.cj %cmp_opt -o %output
// RUN-EXEC: %run %output
// EXEC: %cjc %compile_exe_opt %debugCHIROpt -O2 %n.cj %cmp_opt -o %output
// RUN-EXEC: %run %output

// Overflow inside `try` in constant evaluation is caught (mul).

const func f(a: Int64, b: Int64): Int64 { try { a * b } catch (e: Exception) { 1 } }
const X = f(9223372036854775807, 2)
main(): Int64 { if (X == 1) { 0 } else { 1 } }
