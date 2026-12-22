// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// IRCE must not fold range checks when optimizeNUWCompare rewrites a loop
// but LoopConstrainer fails to split it into pre/main/post loops.
// https://gitcode.com/Cangjie/llvm-project/issues/232

// EXEC: %compiler %cmp_opt -O2 %n.cj -o %n.%suffix
// EXEC-PIPE: %run %run_opt %n.%suffix

@OverflowWrapping
func f(arr: Array<Int64>, k: UInt64, lim: UInt64): Int64 {
    var sum = 0
    var i: UInt64 = 1
    while (i < 100) {
        if (UInt64(sum & 255) + 1 < lim) {
            sum += 1
        } else {
            return -2
        }
        if (i - k < UInt64(arr.size)) {
            sum += arr[Int64(i - k)]
        } else {
            return -1
        }
        i += 1
    }
    return sum
}

main(args: Array<String>): Int64 {
    let arr = Array<Int64>(256 + args.size, repeat: 0)
    let result = f(arr, UInt64(args.size) + 3, UInt64.Max / 2 - UInt64(args.size))
    if (result != -1) {
        println("unexpected result: ${result}")
        return 1
    }
    return 0
}

// ASSERT: regex-not unexpected result
// ASSERT: regex-not core dumped
// ASSERT: regex-not stack trace
