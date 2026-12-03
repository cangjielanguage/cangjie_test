// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %local %f -o %output
// EXEC: %run %run_opt %output %run_args

func expectEqual<T>(expected: T, actual: T) where T <: Equatable<T> {
    if (expected != actual) {
        throw Exception()
    }
}

main() {
    let w: Array<Int64> @local! = Array<Int64>(3, repeat: 0) @local!
    w[0] = 40
    w[1] = 43
    expectEqual(w[0] + w[1], 83)
    expectEqual(40 + w[1], 83)
    expectEqual(w[0] + 43, 83)
    expectEqual(w[0] < w[1], true)

    let maybe: Array<Int64> @local? = w
    expectEqual(maybe[0] + maybe[1], 83)
    expectEqual(w[0] + maybe[1], 83)
}
