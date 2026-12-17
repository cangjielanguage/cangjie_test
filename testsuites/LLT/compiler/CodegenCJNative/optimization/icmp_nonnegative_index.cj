// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -O2 -o %output
// RUN-EXEC-PIPE: %run %run_opt %output | compare %f
// ASSERT: scan-begin ADD_OV_CAUGHT_OOB
// ASSERT: scan-next MUL_OV_CAUGHT_OOB

@OverflowWrapping
func addOverflowIdx(a: Array<Int64>, arr: Array<Int64>): Int64 {
    let idx = a.size + 9223372036854775807
    if (idx < arr.size - 1) {
        return arr[idx]
    }
    return -1
}

@OverflowWrapping
func mulOverflowIdx(a: Array<Int64>, arr: Array<Int64>): Int64 {
    let idx = a.size * 4611686018427388416
    if (idx < arr.size - 1) {
        return arr[idx]
    }
    return -1
}

main(args: Array<String>) {
    let n = args.size   // 不带参数运行时为 0，编译器无法得知
    let arr = Array<Int64>(5 + n, repeat: 42)
    let two = Array<Int64>(2 + n, repeat: 1)
    try {
        println("ADD_OV_NO_THROW: ${addOverflowIdx(two, arr)}")
    } catch (e: IndexOutOfBoundsException) {
        println("ADD_OV_CAUGHT_OOB")
    }
    try {
        println("MUL_OV_NO_THROW: ${mulOverflowIdx(two, arr)}")
    } catch (e: IndexOutOfBoundsException) {
        println("MUL_OV_CAUGHT_OOB")
    }
}
