// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args

interface I<T> {}
interface J<T> <: I<T> {}
interface K<T> <: I<T> {}
interface Marker {}
class D<T, U> <: J<U> {}
extend<V> D<V, Int64> <: I<V> {}
class E<T> <: I<Int64> {}
extend<V> E<V> <: I<V> where V <: Marker {}
class F<T> <: J<T> {}
extend<V> F<V> <: K<V> {}
main() {
    let _ = D<String, Int64>()
    let _ = D<String, String>()
    let _ = E<Int64>()
    let _ = F<Int64>()
}
