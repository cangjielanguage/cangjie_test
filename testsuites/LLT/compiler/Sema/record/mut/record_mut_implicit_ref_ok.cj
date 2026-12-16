// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %compile_exe_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f

struct S {
    var v: Int64 = 5
    mut func a(): Int64 { return v * 10 }
    func nonMut(): Int64 { return v }
    mut func callMut(): Int64 {
        return a()
    }
    func takeNonMut(): Int64 {
        let c = nonMut
        return c()
    }
}

main() {
    var s = S()
    println("${s.callMut()}")
    println("${s.takeNonMut()}")
    0
}

/* SCAN
50
5
*/
