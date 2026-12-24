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

interface Identity<T> {
    func id(value: T): T { value }
    func priority(value: T): Int64 { 1 }
}

interface PairIdentity<T> {
    func pair(value: (T, T)): (T, T) { value }
}

extend<T> CPointer<T> <: Identity<T> {
    public func priority(value: T): Int64 { 2 }
}
extend<T> CPointer<T> <: PairIdentity<T> {}
extend CPointer<Bool> {
    public func unrelated(): Bool { true }
}

main(): Int64 {
    let pointer = CPointer<Int64>()
    if (pointer.id(42) != 42 || CPointer<Float64>().id(1.5) != 1.5) { return 1 }
    let id = pointer.id
    if (id(7) != 7) { return 2 }
    let pair = pointer.pair((4, 5))
    if (pair[0] != 4 || pair[1] != 5) { return 3 }
    if (pointer.priority(0) != 2 || !CPointer<Bool>().unrelated()) { return 4 }
    return 0
}
