// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -O2 -o %output
// RUN-EXEC-PIPE: %run %run_opt %output | compare %f
// ASSERT: scan-begin TRI_CAUGHT
// ASSERT: scan-next OR_CAUGHT
// ASSERT: scan-next EMPTY_CAUGHT

var gSide: Int64 = 0

@OverflowWrapping
func doSide(x: Int64): Unit {
    gSide += x + 1
}

@OverflowWrapping
func triDom(rawIdx: Int64, arr: Array<Int64>): Int64 {
    let idx = rawIdx & 1023
    if (idx >= arr.size - 1) {
        doSide(idx)
    }
    return arr[idx]
}

@OverflowWrapping
func bitwiseOrLen(rawBase: Int64, rawIdx: Int64): Int64 {
    let base = rawBase & 7
    let idx = rawIdx & 7
    let arr = Array<Int64>(base | 1, repeat: 88)
    if (idx <= base) {
        return arr[idx]
    }
    return -1
}

@OverflowWrapping
func emptyUnderflow(rawIdx: Int64, empty: Array<Int64>): Int64 {
    let idx = rawIdx & 7
    if (UInt64(idx) < UInt64(empty.size - 1)) {
        return empty[idx]
    }
    return -1
}

main(args: Array<String>) {
    let z = args.size   // 不带参数运行时为 0，编译器无法得知
    let arr = Array<Int64>(4 + z, repeat: 33)
    let empty = Array<Int64>(z, repeat: 55)
    try { println("TRI_NO_THROW: ${triDom(10 + z, arr)}") } catch (_: IndexOutOfBoundsException) { println("TRI_CAUGHT") }
    try { println("OR_NO_THROW: ${bitwiseOrLen(1 + z, 1 + z)}") } catch (_: IndexOutOfBoundsException) { println("OR_CAUGHT") }
    try { println("EMPTY_NO_THROW: ${emptyUnderflow(z, empty)}") } catch (_: IndexOutOfBoundsException) { println("EMPTY_CAUGHT") }
}
