// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %diag_json %f -o %output

interface Bound {
    func f(): Int64
}

interface I1 {
    func foo<T>(x: T): Int64
}

interface I2 {
    func foo<T>(x: T): Int64 where T <: Bound
}

class Impl <: I1 & I2 {
    public func foo<T>(x: T): Int64 where T <: Bound {
        x.f()
    }
}

main() {
    let i1: I1 = Impl()
    println(i1.foo<Int64>(42))
}

// ASSERT: scan-1 sema_generic_constraint_not_looser
// ASSERT: scan "Errors": 1
