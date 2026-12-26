// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Regression for https://gitcode.com/Cangjie/llvm-project/issues/263.
// CJSimpleRangeAnalysis relocated comparison constants to CI - Diff in a
// 64-bit range, which is not order-preserving under wrapping. For x > 100 it
// concluded that x + 10 > 105 and at -O2 printed 16|0|16| instead of 26|0|16|:
// at x == Int64.Max the addition wraps to a negative value.

// EXEC: %compiler %cmp_opt -O2 %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output 2>&1 | compare %f
// ASSERT: scan 26|0|16|

@OverflowWrapping
func testI64Wrap(x: Int64, b: Int64): Int64 {
    var s: Int64 = b
    if (x > 100) {
        s += 1
    } else {
        if (x < -10) {
            return 0
        }
        s += 2
    }
    let y = x + 10
    if (y > 105) {
        return s + 10
    }
    return s + 20
}

main() {
    var out = ""
    for (v in [Int64.Max, Int64.Min, 120]) {
        out += "${testI64Wrap(v, 5)}|"
    }
    println(out)
}
