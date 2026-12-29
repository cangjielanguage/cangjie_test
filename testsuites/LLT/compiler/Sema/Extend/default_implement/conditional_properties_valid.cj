// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %enableO2 %f -o %output
// EXEC: %run %run_opt %output 2>&1 | compare %f
// ASSERT: scan 1 2 3 3

interface Foo {}
interface Bar {}
class Both <: Foo & Bar {}
interface I { prop p: Int64 { get() { 1 } } }
interface J { prop p: Int64 { get() { 2 } } }
class A<T> {}
extend<T> A<T> <: I where T <: Foo {}
extend<T> A<T> <: J where T <: Bar {}
class OnlyFoo <: Foo {}
class OnlyBar <: Bar {}
class B<T> { public prop p: Int64 { get() { 3 } } }
extend<T> B<T> <: I where T <: Foo {}
extend<T> B<T> <: J where T <: Bar {}

main() {
    let left: I = A<OnlyFoo>()
    let right: J = A<OnlyBar>()
    let a = B<Both>()
    let i: I = a
    let j: J = a
    println("${left.p} ${right.p} ${i.p} ${j.p}")
}
