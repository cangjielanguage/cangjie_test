// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %enableO2 %f -o %output
// EXEC: %run %run_opt %output 2>&1 | compare %f
// ASSERT: scan merged-bounds-ok

interface Bound {
    func f(): Int64
}

interface I1 {
    func foo<T>(x: T): Int64
}

interface I2 {
    func foo<T>(x: T): Int64 where T <: Bound
}

class ValidBound <: Bound {
    public func f(): Int64 {
        0
    }
}

class Impl <: I1 & I2 {
    public func foo<T>(x: T): Int64 {
        7
    }
}

main() {
    let i1: I1 = Impl()
    let i2: I2 = Impl()
    println("merged-bounds-ok ${i1.foo<Int64>(42)} ${i2.foo<ValidBound>(ValidBound())}")
}
