// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Regression for #2261: destructuring a break or continue must preserve loop control flow.
// EXEC: %compiler %cmp_opt -O0 -Woff unused %f -o %output
// EXEC-PIPE-0: %run %output
// EXEC: %compiler %cmp_opt %enableO2 -Woff unused %f -o %output
// EXEC-PIPE-0: %run %output
// EXEC: %compiler %cmp_opt -O0 -g -Woff unused %f -o %output
// EXEC-PIPE-0: %run %output

enum Single { Wrap(Int64) }
enum Nested { Nest(Single, (Int64, String)) }

func tupleBreak(): Int64 {
    var visits = 0
    while (visits < 3) {
        visits += 1
        let (a, b): (Int64, Int64) = break
        visits += a + b
    }
    return visits
}

func enumBreak(): Int64 {
    var visits = 0
    while (visits < 3) {
        visits += 1
        let Wrap(x): Single = break
        visits += x
    }
    return visits
}

func tupleContinue(): Int64 {
    var visits = 0
    while (visits < 3) {
        visits += 1
        var (a, (b, _)): (Int64, (Int64, Bool)) = continue
        a += b
        visits += a
    }
    return visits
}

func enumContinue(): Int64 {
    var visits = 0
    while (visits < 3) {
        visits += 1
        var Nest(Wrap(x), (y, _)): Nested = continue
        x += y
        visits += x
    }
    return visits
}

main(): Int64 {
    if (tupleBreak() != 1 || enumBreak() != 1) { return 1 }
    if (tupleContinue() != 3 || enumContinue() != 3) { return 2 }
    return 0
}
