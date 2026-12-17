// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler --experimental --enable-local-mode -O0 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
ok
*/
// EXEC: %compiler --experimental --enable-local-mode -O2 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
ok
*/
// EXEC: %compiler --experimental --enable-local-mode -O2 -g %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
ok
*/

func useLocalQ<T>(x: T @ local?): Unit {
    var v: T @ local? = x
    let _ = v
}
main() {
    useLocalQ<Int64>(42)
    println("ok")
}
