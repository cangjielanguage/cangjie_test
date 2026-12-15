// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: %n.lib.cj
// EXEC: %compiler -O0 %f %n.lib.cj -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
8
*/
// EXEC: %compiler -O2 %f %n.lib.cj -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
8
*/
// EXEC: %compiler -O2 -g %f %n.lib.cj -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
8
*/

var closure = holder()

main() {
    println(closure(1))
}
