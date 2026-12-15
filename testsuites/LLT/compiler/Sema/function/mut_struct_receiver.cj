// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Regression: calling a mutable function on a stack-allocated struct variable and ordinary
// member operations on a generic type parameter bounded by a class remain legal after the
// generic class-like receiver checks were tightened.

// EXEC: %compiler %cmp_opt %compile_exe_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f

struct S {
    public var n: Int64 = 0
    public mut func bump(): Unit {
        n += 1
    }
}

class Base {
    public var v: Int64 = 1
    public func touch(): Unit {}
}

func useBase<T>(x: T): Unit where T <: Base {
    var y = x
    y.touch()
    println(y.v)
}

main() {
    var s = S()
    s.bump()
    s.bump()
    useBase(Base())
    println(s.n)
    0
}

/* SCAN
1
2
*/
