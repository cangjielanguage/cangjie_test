// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler %cmp_opt -O0 %f -o %output.O0
// EXEC: %run %run_opt %output.O0 %run_args
// EXEC: %run %run_opt %output.O0 %run_args change
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// EXEC: %run %run_opt %output %run_args
// EXEC: %run %run_opt %output %run_args change

// Issue #1355: a join must distinguish opposite zero signs, even though +0.0 == -0.0.
// The last two tuple elements also cover joins of zeros with the same sign.
func pickZeros32(change: Bool): (Float32, Float32, Float32, Float32) {
    var positive: Float32 = 0.0
    var negative: Float32 = -0.0
    var samePositive: Float32 = 0.0
    var sameNegative: Float32 = -0.0
    if (change) {
        positive = -0.0
        negative = 0.0
        samePositive = 0.0
        sameNegative = -0.0
    }
    return (positive - 0.0, negative - 0.0, samePositive - 0.0, sameNegative - 0.0)
}

func pickZeros64(change: Bool): (Float64, Float64, Float64, Float64) {
    var positive: Float64 = 0.0
    var negative: Float64 = -0.0
    var samePositive: Float64 = 0.0
    var sameNegative: Float64 = -0.0
    if (change) {
        positive = -0.0
        negative = 0.0
        samePositive = 0.0
        sameNegative = -0.0
    }
    return (positive - 0.0, negative - 0.0, samePositive - 0.0, sameNegative - 0.0)
}

func checkZero(value: Float32, negative: Bool): Bool {
    return value == 0.0 && (1.0 / value < 0.0) == negative
}

func checkZero(value: Float64, negative: Bool): Bool {
    return value == 0.0 && (1.0 / value < 0.0) == negative
}

main(args: Array<String>): Int64 {
    // Keep the branch condition unknown at compile time and exercise both inputs.
    let change = args.size > 0
    let (positive32, negative32, samePositive32, sameNegative32) = pickZeros32(change)
    if (!checkZero(positive32, change) || !checkZero(negative32, !change) ||
        !checkZero(samePositive32, false) || !checkZero(sameNegative32, true)) {
        println("Float32 zero sign was lost at a branch join")
        return 1
    }
    let (positive64, negative64, samePositive64, sameNegative64) = pickZeros64(change)
    if (!checkZero(positive64, change) || !checkZero(negative64, !change) ||
        !checkZero(samePositive64, false) || !checkZero(sameNegative64, true)) {
        println("Float64 zero sign was lost at a branch join")
        return 1
    }
    return 0
}
