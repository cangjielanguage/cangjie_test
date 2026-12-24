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

// Issue #2111: native casts must wrap at the target's width before range propagation.
// Both inputs become negative Int32 / zero UInt32, but remain positive at 64 bits.
@OverflowWrapping
func signedNative(cb: Bool): Int64 {
    let x: Int64 = if (cb) { 2147483648i64 } else { 6442450944i64 }
    let y = IntNative(x)
    if (y > 0) { return 111 }
    return 222
}

@OverflowWrapping
func unsignedNative(cb: Bool): Int64 {
    let x: UInt64 = if (cb) { 4294967296u64 } else { 8589934592u64 }
    let y = UIntNative(x)
    if (y > 0) { return 111 }
    return 222
}

@OverflowWrapping
func signed32(cb: Bool): Int64 {
    let x: Int64 = if (cb) { 2147483648i64 } else { 6442450944i64 }
    let y = Int32(x)
    if (y > 0) { return 111 }
    return 222
}

@OverflowWrapping
func unsigned32(cb: Bool): Int64 {
    let x: UInt64 = if (cb) { 4294967296u64 } else { 8589934592u64 }
    let y = UInt32(x)
    if (y > 0) { return 111 }
    return 222
}

func signed64(cb: Bool): Int64 {
    let x: Int64 = if (cb) { 2147483648i64 } else { 6442450944i64 }
    if (x > 0) { return 111 }
    return 222
}

func unsigned64(cb: Bool): Int64 {
    let x: UInt64 = if (cb) { 4294967296u64 } else { 8589934592u64 }
    if (x > 0) { return 111 }
    return 222
}

main(): Int64 {
    // The oracle uses representable type bounds, independent of the wrapping casts above.
    let signedExpected: Int64 = if (Int64(IntNative.Max) == 2147483647) { 222 } else { 111 }
    let unsignedExpected: Int64 = if (UInt64(UIntNative.Max) == 4294967295u64) { 222 } else { 111 }
    if (signedNative(true) != signedExpected || signedNative(false) != signedExpected) { return 1 }
    if (unsignedNative(true) != unsignedExpected || unsignedNative(false) != unsignedExpected) { return 2 }
    if (signed32(true) != 222 || signed32(false) != 222) { return 3 }
    if (unsigned32(true) != 222 || unsigned32(false) != 222) { return 4 }
    if (signed64(true) != 111 || signed64(false) != 111) { return 5 }
    if (unsigned64(true) != 111 || unsigned64(false) != 111) { return 6 }
    return 0
}
