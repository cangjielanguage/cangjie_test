// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args

class Pair<R, T, U> {
    let first: T
    let second: U
    init(x: T, y: U) {
        first = x
        second = y
    }
}
type Alias<R, T, U> = Pair<R, T, U>
type Same<X> = Alias<Int64, X, X>
type Nested<X> = Alias<Int64, X, Array<X>>

class Box<R, T, U> {
    let value: U
    init(x: U) { value = x }
}
type Inner<R, T, U> = Box<R, T, U>
type Outer<X> = Inner<Int64, X, X>

main(): Int64 {
    // Only U is present in the constructor. It must also determine T.
    let inferred = Outer(42)
    let exact: Box<Int64, Int64, Int64> = inferred
    let pair = Nested(1, [2])
    let same = Same("a", "b")
    if (exact.value != 42 || pair.first != 1 || pair.second[0] != 2 || same.second != "b") {
        return 1
    }
    0
}
