// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args

// B<A<Seed>> does not implement Marker, so A's extension no longer applies.
interface Marker {}
class Seed <: Marker {}
class A<T> {}
class B<T> {}
extend<T> A<T> where T <: Marker {
    func f(_: B<A<T>>): Unit {}
}
extend<T> B<T> {
    func g(_: A<B<T>>): Unit {}
}
main() {
    let a = A<Seed>()
    a.f(B<A<Seed>>())
}
