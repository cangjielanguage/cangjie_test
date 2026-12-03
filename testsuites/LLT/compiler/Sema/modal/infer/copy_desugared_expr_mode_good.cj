// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %local %f -o %output
// EXEC: %run %run_opt %output %run_args

struct Operand {
    public operator func -(): Int64 @local! { 43 }
    public operator func +(other: Operand): Int64 @local? { 43 }
    public operator func [](index: Int64): Int64 @local! { 43 }
    public operator func ()(): Int64 @local? { 43 }
}

func expectEqual<T>(expected: T, actual: T) where T <: Equatable<T> {
    if (expected != actual) {
        throw Exception()
    }
}

main() {
    let operand = Operand()
    expectEqual(40 + -operand, 83)
    expectEqual(40 + (operand + operand), 83)
    expectEqual(40 + operand[0], 83)
    expectEqual(40 + operand(), 83)
    expectEqual(40 < -operand, true)
    expectEqual(40 < (operand + operand), true)
    expectEqual(-(40 + -operand), -83)
}
