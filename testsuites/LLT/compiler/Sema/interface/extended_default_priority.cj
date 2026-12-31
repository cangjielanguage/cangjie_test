// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args

interface Original<T> {
    func read(_: T): Int64 { 1 }
    prop value: Int64 { get() { 3 } }
}

interface Added {
    func read(_: Int64): Int64 { 2 }
    func read(_: String): Int64 { 5 }
    prop value: Int64 { get() { 4 } }
}

class Box<T> <: Original<T> {}
extend Box<Int64> <: Added {}

struct Record<T> <: Original<T> {}
extend Record<Int64> <: Added {}

enum Choice<T> <: Original<T> { Item(T) }
extend Choice<Int64> <: Added {}

interface Fixed {
    func getValue(_: Int64): Int64 { 6 }
    prop items: Array<Int64> { get() { [8] } }
}

interface Generic<T> {
    func getValue(_: T): T { throw Exception() }
    prop items: Array<T> { get() { Array<T>() } }
}

class Container<T> <: Fixed {}
extend Container<Int64> <: Generic<Int64> {}

main(): Int64 {
    let choice = Choice<Int64>.Item(1)
    if (Record<Int64>().read(0) != 1 || choice.read(0) != 1) {
        return 5
    }
    let box = Box<Int64>()
    let added: Added = box
    if (box.read(0) != 1 || added.read(0) != 1 || box.read("x") != 5) {
        return 1
    }
    if (box.value != 3 || added.value != 3) {
        return 2
    }
    let container = Container<Int64>()
    let generic: Generic<Int64> = container
    if (container.getValue(0) != 6 || generic.getValue(0) != 6) {
        return 3
    }
    if (container.items[0] != 8 || generic.items[0] != 8) {
        return 4
    }
    0
}
