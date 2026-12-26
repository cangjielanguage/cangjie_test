// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Regression for https://gitcode.com/Cangjie/llvm-project/issues/263.
// The array length covers every non-negative Int8 index, so earlier
// optimization reduces the bounds check to a sign test. The old 64-bit range
// model concluded that x + 10 was non-negative for 100 < x < 127 and bypassed
// that check. At x == 120 the addition wraps to -126 and must throw.

// EXEC: %compiler %cmp_opt -O2 %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output 2>&1 | compare %f
// ASSERT: scan CAUGHT_OOB

@OverflowWrapping
public func arrayIndex(x: Int8): Int64 {
    let a = Array<Int64>(128, repeat: 0) // 128 covers every non-negative Int8 index.
    let y = x + 10i8 // 120 + 10 wraps to -126.
    if (x > 100i8 && x < 127i8) {
        return a[Int64(y)]
    }
    return -1
}

main() {
    try {
        println("NO_THROW: ${arrayIndex(120i8)}")
    } catch (_: IndexOutOfBoundsException) {
        println("CAUGHT_OOB")
    }
}
