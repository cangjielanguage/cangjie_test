// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Regression for https://gitcode.com/Cangjie/llvm-project/issues/266.
// CJSimpleRangeAnalysis used to copy the outer add's nsw flag when folding
// the wrapping and checked additions into one add. At Int64.Max the inner
// addition wraps, so the folded addition must not claim signed no-wrap.
// The incorrect flag let InstCombine fold the comparison and print 2 at -O2.

// EXEC: %compiler %cmp_opt -O2 %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output | compare %f
// ASSERT: scan RESULT: 1

const LIMIT: Int64 = 100
const CHECKED_ADDEND: Int64 = 5

@OverflowWrapping
func wrapAdd1(x: Int64): Int64 {
    return x + 1
}

@OverflowThrowing
func checkedAdd5(a: Int64): Int64 {
    return a + CHECKED_ADDEND
}

func test(x: Int64): Int64 {
    let a = wrapAdd1(x)
    if (a < LIMIT) {
        let b = checkedAdd5(a)
        if (b < x) {
            return 1
        }
    }
    return 2
}

main() {
    println("RESULT: ${test(Int64.Max)}")
}
