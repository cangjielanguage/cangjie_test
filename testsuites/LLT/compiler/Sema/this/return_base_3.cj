// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output

open class C {
    func f(c: Bool) {
        if (c) {
            return C()
        }
        this
    }
}

class D <: C {}

func use(x: C): Int64 {
    100
}

func use(x: D): Int64 {
    200
}

main(): Int64 {
    let d = D()
    println(use(d.f(true)))
    0
}

/* SCAN
100
*/
