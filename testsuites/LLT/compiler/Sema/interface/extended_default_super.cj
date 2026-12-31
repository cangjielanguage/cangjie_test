// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args

interface Original<T> { func read(_: T): Int64 { 1 } }
interface Added {
    func read(_: Int64): Int64 { 2 }
    func read(_: String): Int64 { 3 }
}
open class Box<T> <: Original<T> {}
open class Middle<A, B> <: Box<B> {}
class Child<T> <: Box<T> {}
class Deep<T> <: Middle<String, T> {}
extend Child<Int64> <: Added {}
extend Deep<Int64> <: Added {}

main(): Int64 {
    let child = Child<Int64>()
    let added: Added = child
    if (child.read(0) != 1 || added.read(0) != 1 || child.read("x") != 3) {
        return 1
    }
    let deep = Deep<Int64>()
    let inherited: Added = deep
    if (deep.read(0) != 1 || inherited.read(0) != 1 || deep.read("x") != 3) {
        return 2
    }
    0
}
