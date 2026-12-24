// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler %cmp_opt -O0 --fno-chir-function-inlining %f -o %output
// RUN-EXEC: %run %output
// EXEC: %compiler %cmp_opt -O1 --fno-chir-function-inlining %f -o %output
// RUN-EXEC: %run %output
// EXEC: %compiler %cmp_opt -O2 --fno-chir-function-inlining %f -o %output
// RUN-EXEC: %run %output
// EXEC: %compiler %cmp_opt -Os --fno-chir-function-inlining %f -o %output
// RUN-EXEC: %run %output
// EXEC: %compiler %cmp_opt -Oz --fno-chir-function-inlining %f -o %output
// RUN-EXEC: %run %output
// EXEC: %compiler %cmp_opt -O2 %disableConstPropagation --fno-chir-function-inlining %f -o %output
// RUN-EXEC: %run %output

// Issue #2111: native literal domains and arithmetic must use the target's width.
// Joining Max and Max - 1 prevents constant propagation from deciding the result.
@OverflowWrapping
func signedIncrement(cb: Bool): Int64 {
    let x: IntNative = if (cb) { IntNative.Max } else { IntNative.Max - 1 }
    let y = x + 1
    if (y > 0) { return 111 }
    return 222
}

@OverflowWrapping
func unsignedIncrement(cb: Bool): Int64 {
    let x: UIntNative = if (cb) { UIntNative.Max } else { UIntNative.Max - 1 }
    let y = x + 1
    if (y > 0) { return 111 }
    return 222
}

main(): Int64 {
    // Max + 1 wraps to a non-positive value; (Max - 1) + 1 remains positive.
    if (signedIncrement(true) != 222 || signedIncrement(false) != 111) { return 1 }
    if (unsignedIncrement(true) != 222 || unsignedIncrement(false) != 111) { return 2 }
    return 0
}
