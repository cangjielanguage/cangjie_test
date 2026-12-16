// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// optimizeNUWCompare must guard "c - b" with an unsigned compare. The bound
// "lim" of the "t < lim" check has its high bit set, so a signed compare
// takes it for a negative value, selects the zero arm and turns a check that
// always holds into a failing one.
// https://gitcode.com/Cangjie/llvm-project/issues/232

// EXEC: %compiler %cmp_opt -O2 %n.cj -o %n.%suffix
// EXEC-PIPE: %run %run_opt %n.%suffix

@OverflowWrapping
func f(arr: Array<Int64>, k: UInt64, lim: UInt64, s: UInt64): Int64 {
    var sum: Int64 = 0
    var i: UInt64 = s & 255
    while (i < 100) {
        let idx: UInt64 = i - k
        let t: UInt64 = UInt64(sum & 255) + 1
        if (t < lim) {
            sum += 1
        } else {
            return -2
        }
        if (idx < UInt64(arr.size)) {
            sum += arr[Int64(idx)]
        } else {
            return -1
        }
        i += 1
    }
    return sum
}

main(args: Array<String>): Int64 {
    let arr = Array<Int64>(256 + args.size * 16, { x => x })
    let k: UInt64 = UInt64(args.size) + 3
    let lim: UInt64 = UInt64.Max - UInt64(args.size) * 2
    let result = f(arr, k, lim, 1)
    if (result != -1) {
        println("unexpected result: ${result}")
        return 1
    }
    return 0
}

// ASSERT: regex-not unexpected result
// ASSERT: regex-not core dumped
// ASSERT: regex-not stack trace
