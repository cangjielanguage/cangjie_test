// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler %cmp_opt -O0 %f -o %output.O0
// EXEC: %run %run_opt %output.O0 0 1 3 18446744073709551615 %run_args
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// EXEC: %run %run_opt %output 0 1 3 18446744073709551615 %run_args
// EXEC: %compiler %cmp_opt -O2 --int-overflow wrapping %f -o %output.wrap
// EXEC: %run %run_opt %output.wrap 0 1 3 18446744073709551615 %run_args
// EXEC: %compiler %cmp_opt -O2 --int-overflow saturating %f -o %output.sat
// EXEC: %run %run_opt %output.sat 0 1 3 18446744073709551615 %run_args

import std.convert.*

func zeroPower(n: UInt64): Int64 {
    return 0 ** n
}

func onePower(n: UInt64): Int64 {
    return 1 ** n
}

func zeroExponent(a: Int64): Int64 {
    return a ** 0
}

func branch(n: UInt64): Int64 {
    if (0 ** n == 1) {
        return 17
    }
    return 23
}

main(args: Array<String>): Int64 {
    // Runtime arguments keep the exponent unknown during constant analysis.
    for (arg in args) {
        let n = UInt64.parse(arg)
        let expected = if (n == 0) { 1 } else { 0 }
        if (zeroPower(n) != expected) { return 1 }
        if (onePower(n) != 1) { return 2 }
        if (zeroExponent(expected) != 1) { return 5 }

        let expectedBranch = if (n == 0) { 17 } else { 23 }
        if (branch(n) != expectedBranch) { return 3 }
    }
    if (0 ** 0 != 1 || 0 ** 3 != 0) { return 4 }
    return 0
}
