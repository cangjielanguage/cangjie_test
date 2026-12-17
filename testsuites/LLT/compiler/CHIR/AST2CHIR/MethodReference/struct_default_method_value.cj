// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler -O0 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
50
*/
// EXEC: %compiler -O2 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
50
*/
// EXEC: %compiler -O2 -g %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
50
*/

// Regression for cangjie_compiler #1787, case 1: the non-mut default
// method needs an interface receiver loaded and boxed from the struct value.
interface I {
    func getv(): Int64
    func a(): Int64 { return getv() * 10 }
}

struct S <: I {
    var v: Int64 = 5
    public func getv(): Int64 { return v }
    mut func b(): Int64 {
        let c = a
        return c()
    }
}

main(): Int64 {
    var s = S()
    println("${s.b()}")
    return 0
}
