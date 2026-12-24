// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: regex error: class 'D' inherits or implements duplicate interface 'I2'

interface I2<T> {}
interface J<T> <: I2<T> {}
class D<T, U> <: J<U> {}
extend<T2, T3> D<T2, T3> <: I2<T2> {
    public func h(): Int64 { 42 }
}
main(): Int64 {
    let d = D<Int64, Int64>()
    println(d.h())
    0
}
