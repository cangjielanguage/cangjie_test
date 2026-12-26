// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Regression for https://gitcode.com/Cangjie/llvm-project/issues/266.
// The outer checked addition proves nuw only for a + 5, not for the folded
// x + 7 after the inner wrapping addition. Propagating nuw used to make the
// array bounds check unconditionally true at -O2; arr[-1] then read the array
// length field and printed NO_THROW: 6 instead of throwing.

// EXEC: %compiler %cmp_opt -O2 %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output 2>&1 | compare %f
// ASSERT: scan CAUGHT_OOB

import std.convert.*

const LIMIT: UInt64 = 100u64
const WRAP_ADDEND: UInt64 = 2u64
const CHECKED_ADDEND: UInt64 = 5u64

@OverflowWrapping
func toU(v: Int64): UInt64 {
    return UInt64(v)
}

@OverflowWrapping
func toI(v: UInt64): Int64 {
    return Int64(v)
}

@OverflowWrapping
func uwrapAdd2(v: UInt64): UInt64 {
    return v + WRAP_ADDEND
}

@OverflowThrowing
func uadd5(v: UInt64): UInt64 {
    return v + CHECKED_ADDEND
}

main() {
    let x = Int64.parse("-1")
    let xU = toU(x)
    let a = uwrapAdd2(xU)
    if (a < LIMIT) {
        let n = toI(uadd5(a))
        let arr = Array<Int64>(n, repeat: 0)
        let idx = toI(xU)
        try {
            let value = arr[idx]
            println("NO_THROW: ${value}")
        } catch (_: IndexOutOfBoundsException) {
            println("CAUGHT_OOB")
        }
    }
}
