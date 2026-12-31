// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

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

main() {
    let _ = Same(42, "bad")
    let _ = Nested(42, ["bad"])
}

// ASSERT: scan-2 error: unable to infer generic argument of this function
