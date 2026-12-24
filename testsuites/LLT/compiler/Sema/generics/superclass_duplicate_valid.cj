// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args

interface I<T> {}
open class Base<T, U> <: I<T> & I<U> {}
open class Middle<X, Y> <: Base<Y, Array<X>> {}
class Leaf<V> <: Middle<V, Array<Int64>> {}
interface J<T> <: I<T> {}
open class Parent<T> <: I<T> {}
class Child<T> <: Parent<T> & J<T> {}
main() {
    let _ = Leaf<String>()
    let _ = Child<Int64>()
}
