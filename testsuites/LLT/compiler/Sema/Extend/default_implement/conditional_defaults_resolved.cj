// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %enableO2 %f -o %output
// EXEC: %run %run_opt %output 2>&1 | compare %f
// ASSERT: scan 3 3 3 3

interface Foo {}
interface Bar {}
class FooBar <: Foo & Bar {}
interface I1 {
    func f(): Int64 { 1 }
}
interface I2 {
    func f(): Int64 { 2 }
}
class A<T> { public func f(): Int64 { 3 } }
extend<T> A<T> <: I1 where T <: Foo {}
extend<T> A<T> <: I2 where T <: Bar {}

func callI1<X>(x: X): Int64 where X <: I1 { x.f() }
func callI2<X>(x: X): Int64 where X <: I2 { x.f() }

main() {
    let a = A<FooBar>()
    let i1: I1 = a
    let i2: I2 = a
    println("${i1.f()} ${i2.f()} ${callI1(a)} ${callI2(a)}")
}
