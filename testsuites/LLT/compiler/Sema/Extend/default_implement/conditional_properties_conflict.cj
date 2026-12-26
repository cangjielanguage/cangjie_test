// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output
// ASSERT: scan-1 interface property 'p: Int64' must be implemented in 'A<Class-Both>'
// ASSERT: scan-1 1 error generated

interface Foo {}
interface Bar {}
class Both <: Foo & Bar {}
interface I { prop p: Int64 { get() { 1 } } }
interface J { prop p: Int64 { get() { 2 } } }
class A<T> {}
extend<T> A<T> <: I where T <: Foo {}
extend<T> A<T> <: J where T <: Bar {}
main() {
    let a = A<Both>()
    let i: I = a
    let j: J = a
    println("${i.p} ${j.p}")
}
