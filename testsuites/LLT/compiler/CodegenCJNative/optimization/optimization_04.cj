// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Regression for https://gitcode.com/Cangjie/llvm-project/issues/245:
// The CJSimpleRangeAnalysis pass (enabled only via `--cangjie-pipeline` at -O2)
// widened the constant range of `x + Diff` only for the `icmp ult`/`ule`
// predicates. `Array.[]` emits `icmp ugt`/`uge` bounds checks, so after
// `arr[x]` limited `x` to `[0, len)` the pass did not account for `x - 1`
// wrapping to a huge unsigned value when `x == 0`, and folded away the check
// of `arr[x - 1]`. The program then read memory in front of the array instead
// of throwing `IndexOutOfBoundsException`. The second check must be kept, so
// `-O2` must print `CAUGHT_OOB`.

// EXEC: %compiler %cmp_opt -O2 %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output 2>&1 | compare %f
// ASSERT: scan-begin IN_BOUNDS: (300, 200)
// ASSERT: scan-next CAUGHT_OOB

@OverflowWrapping
func probe(x: Int64): (Int64, Int64) {
    let arr = [100, 200, 300, 400]
    let a = arr[x]
    let b = arr[x - 1]
    return (a, b)
}

main(args: Array<String>) {
    let x = args.size // 0 when run without arguments; unknown to the compiler
    let ok = probe(x + 2) // both indices are in bounds, nothing is thrown
    println("IN_BOUNDS: (${ok[0]}, ${ok[1]})")
    try {
        let r = probe(x) // x == 0: arr[x - 1] wraps to -1 and must be rejected
        println("NO_THROW: (${r[0]}, ${r[1]})")
    } catch (e: IndexOutOfBoundsException) {
        println("CAUGHT_OOB")
    }
}
