// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %enableO2 %f -o %output
// EXEC: %run %run_opt %output 2>&1 | compare %f
// ASSERT: scan 1 1 1 1 1

interface I {
    func f(): Int64
}

open class G<T> {
    public open func f(): Int64 {
        1
    }
}

extend G<Int64> <: I {}

interface J {
    func f(): Int64 {
        7
    }
}

open class D<T> {
    public open func f(): Int64 {
        1
    }
}

extend D<Int64> <: J {}

main(): Int64 {
    let a: G<String> = G<String>()
    let b: G<Bool> = G<Bool>()
    let d: D<String> = D<String>()
    let i: I = G<Int64>()
    let j: J = D<Int64>()
    println("${a.f()} ${b.f()} ${d.f()} ${i.f()} ${j.f()}")
    0
}
