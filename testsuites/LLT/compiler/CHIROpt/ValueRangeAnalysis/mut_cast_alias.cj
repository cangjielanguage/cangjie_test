// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler --experimental --enable-local-mode -O0 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
mut_func=42
mut_prop_v=42 mut_prop_p=42
*/
// EXEC: %compiler --experimental --enable-local-mode -O2 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
mut_func=42
mut_prop_v=42 mut_prop_p=42
*/
// EXEC: %compiler --experimental --enable-local-mode -O2 -g %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
mut_func=42
mut_prop_v=42 mut_prop_p=42
*/

struct S {
    var v: Int64 = 10
    mut func setF(this @ local?, x: Int64): Unit { v = x }
    public mut prop p: Int64 @ local? {
        get() { v }
        set(val) { v = val }
    }
}

main() {
    var s1 = S()
    s1.setF(42)
    println("mut_func=${s1.v}")

    var s2 = S()
    s2.p = 42
    println("mut_prop_v=${s2.v} mut_prop_p=${s2.p}")
}
