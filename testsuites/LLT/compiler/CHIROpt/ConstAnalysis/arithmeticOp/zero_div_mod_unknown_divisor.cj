// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler %cmp_opt -O0 %f -o %output.O0
// EXEC: %run %run_opt %output.O0 0 1 5 -5 %run_args
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// EXEC: %run %run_opt %output 0 1 5 -5 %run_args
// EXEC: %compiler %cmp_opt -Os %f -o %output.Os
// EXEC: %run %run_opt %output.Os 0 1 5 -5 %run_args
// EXEC: %compiler %cmp_opt -O2 %disableFuncInlining %f -o %output.no_inline
// EXEC: %run %run_opt %output.no_inline 0 1 5 -5 %run_args

import std.convert.*

// Keep ordinary Div/Mod expressions outside try/catch when inlining is disabled.
func signedDiv(a: Int64): Int64 {
    return 0 / a
}

func signedMod(a: Int64): Int64 {
    let zero = a - a
    return zero % a
}

func unsignedDiv(a: UInt64): UInt64 {
    let zero = a - a
    return zero / a
}

func unsignedMod(a: UInt64): UInt64 {
    return 0 % a
}

func signedTry(a: Int64): Int64 {
    var caught = 0
    try {
        if (0 / a != 0) { return -1 }
    } catch (_: ArithmeticException) {
        caught += 1
    }
    try {
        if (0 % a != 0) { return -2 }
    } catch (_: ArithmeticException) {
        caught += 1
    }
    // Constant propagation also exposes a zero dividend in these expressions.
    let zero = a - a
    try {
        if (zero / a != 0) { return -3 }
    } catch (_: ArithmeticException) {
        caught += 1
    }
    try {
        if (zero % a != 0) { return -4 }
    } catch (_: ArithmeticException) {
        caught += 1
    }
    return caught
}

func unsignedTry(a: UInt64): Int64 {
    var caught = 0
    try {
        if (0 / a != 0) { return -1 }
    } catch (_: ArithmeticException) {
        caught += 1
    }
    try {
        if (0 % a != 0) { return -2 }
    } catch (_: ArithmeticException) {
        caught += 1
    }
    let zero = a - a
    try {
        if (zero / a != 0) { return -3 }
    } catch (_: ArithmeticException) {
        caught += 1
    }
    try {
        if (zero % a != 0) { return -4 }
    } catch (_: ArithmeticException) {
        caught += 1
    }
    return caught
}

main(args: Array<String>): Int64 {
    // Runtime arguments keep divisors unknown even after function inlining.
    for (arg in args) {
        let a = Int64.parse(arg)
        let expected = if (a == 0) { 4 } else { 0 }
        if (signedTry(a) != expected) { return 1 }

        var caught = 0
        try {
            if (signedDiv(a) != 0) { return 2 }
        } catch (_: ArithmeticException) {
            caught += 1
        }
        try {
            if (signedMod(a) != 0) { return 3 }
        } catch (_: ArithmeticException) {
            caught += 1
        }
        if (caught != expected / 2) { return 4 }

        if (a >= 0) {
            let u = UInt64(a)
            if (unsignedTry(u) != expected) { return 5 }
            caught = 0
            try {
                if (unsignedDiv(u) != 0) { return 6 }
            } catch (_: ArithmeticException) {
                caught += 1
            }
            try {
                if (unsignedMod(u) != 0) { return 7 }
            } catch (_: ArithmeticException) {
                caught += 1
            }
            if (caught != expected / 2) { return 8 }
        }
    }
    return 0
}
