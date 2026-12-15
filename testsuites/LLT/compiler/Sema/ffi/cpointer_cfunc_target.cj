// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Regression: an untyped CPointer() may target CFunc (null C function pointer) as well as
// generic supertypes of CPointer<T>, without being rejected by pointer-target inference checks.

// EXEC: %compiler %cmp_opt %compile_exe_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f

interface I<T> where T <: CType {}

extend<T> CPointer<T> <: I<T> {}

func take(p: CPointer<Unit>, i: I<Unit>, f: CFunc<(Int64) -> Int64>): Unit {}

main() {
    take(CPointer(), CPointer(), CPointer())
    println("ok")
    0
}

/* SCAN
ok
*/
