// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// RUN-EXEC: %run %output
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// RUN-EXEC: %run %output

interface I1 { func foo(): Int64 { 1 } }
interface I2 { func foo(): Int64 { 2 } }
interface I3 { func foo(): Int64 { 3 } }
class B <: I1 {}
class C <: I2 {}
class D <: I3 {}
class A<T> {}
interface Shared { func shared(): Int64 }
extend<U> A<U> { public func shared(): Int64 { 7 } }
extend<X> A<X> <: Shared where X <: I1 {}

extend<V> A<V> <: I3 where V <: I3 {}
extend<T> A<T> <: I1 where T <: I1 {}
extend<Element> A<Element> <: I2 where Element <: I2 {}

main(): Int64 {
    let shared: Shared = A<B>()
    if (shared.shared() != 7) { return 1 }
    let first: I1 = A<B>()
    let second: I2 = A<C>()
    let third: I3 = A<D>()
    if (first.foo() != 1 || second.foo() != 2 || third.foo() != 3) { return 1 }
    return 0
}
