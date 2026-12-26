// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Regression for https://gitcode.com/Cangjie/llvm-project/issues/263.
// CJSimpleRangeAnalysis modeled Int8 wrapping arithmetic with 64-bit ranges.
// At -O2 it incorrectly threaded the branches below and printed
// 0/11|0/11|16/22| instead of preserving the wrapping results.

// EXEC: %compiler %cmp_opt -O2 %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output 2>&1 | compare %f
// ASSERT: scan 0/21|0/21|26/22|

@OverflowWrapping
func testI8Wrap(x: Int8, b: Int64): Int64 {
    var s: Int64 = b
    if (x > 100i8) {
        s += 1
    } else {
        if (x < -10i8) {
            return 0
        }
        s += 2
    }
    let y = x + 10i8
    if (y > 105i8) {
        return s + 10
    }
    return s + 20
}

@OverflowWrapping
func testI8Sub(x: Int8, c: Int8): Int64 {
    var s: Int64 = 0
    if (x < c) {
        s += 1
    } else {
        if (x > 120i8) {
            return 77
        }
        s += 2
    }
    let y = x - 20i8
    if (y < c) {
        return s + 10
    }
    return s + 20
}

main() {
    var out = ""
    for (v in [-128i8, -120i8, 120i8]) {
        out += "${testI8Wrap(v, 5)}/${testI8Sub(v, -100i8)}|"
    }
    println(out)
}
