// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output

interface Eq<T> {}
class A <: Eq<A> {}
class Mid<Z> where Z <: Eq<Z> {}
class Foo<X, Y> where X <: Mid<Y> {}
class Box<X> where X <: Eq<X> {}

extend<U> Box<U> <: Eq<Box<U>> {}

extend<T> Foo<Mid<T>, T> where T <: Eq<T> {
    func probe(): Int64 { 1 }
}

extend<T> Box<Box<T>> where T <: Eq<T> {
    func probe(): Int64 { 2 }
}

main(): Int64 {
    let foo = Foo<Mid<A>, A>()
    let box = Box<Box<A>>()
    if (foo.probe() == 1 && box.probe() == 2) {
        return 0
    }
    1
}
