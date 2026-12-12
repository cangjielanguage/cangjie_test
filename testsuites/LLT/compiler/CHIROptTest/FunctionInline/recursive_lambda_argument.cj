// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler -O0 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
42,100,100
*/
// EXEC: %compiler -O2 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
42,100,100
*/
// EXEC: %compiler -O2 -g %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
42,100,100
*/

func helper(): Int64 { 42 }
func easy2(f: () -> Int64, n: Int64): Int64 {
    if (n <= 0) { return f() }
    return easy2({ => 100 }, n - 1)
}
main() {
    println("${easy2(helper, 0)},${easy2(helper, 2)},${easy2(helper, 100)}")
}
