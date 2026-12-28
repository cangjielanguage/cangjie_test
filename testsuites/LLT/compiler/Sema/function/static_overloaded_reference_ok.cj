// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output

class C {
    func m(): Int64 { 1 }
    func m(i: Int64): Int64 { i }

    static func f(c: C): (Int64) -> Int64 {
        return c.m
    }

    func s(): () -> Int64 {
        return m
    }
}

main(): Int64 {
    let c = C()
    return C.f(c)(1) - c.s()()
}
