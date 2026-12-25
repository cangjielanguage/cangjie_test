/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// Regression for https://gitcode.com/Cangjie/cangjie_compiler/issues/1475
// ArrayGetRefOpt (GetRefToArrayElem) rewrote the by-value array element read
// into an element reference captured by the closure; ClosureConversion then
// created an uninitialized $Captured_Struct-Pair box, so at -O2/-Os/-Oz the
// closure read 0 instead of the captured copy's field values (42 + 58 = 100).
// NOTE: this testcase fails on SDKs without the fix (O2 prints 0).
// The fix landed in cangjie_compiler main (692aa5b5) on 2026-12-19.
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: scan 100

struct Pair {
    let x: Int64
    let y: Int64
    init(x: Int64, y: Int64) {
        this.x = x
        this.y = y
    }
}

func deferSum(p: Pair): () -> Int64 {
    return { => p.x + p.y }
}

main() {
    let arr = [Pair(42, 58)]
    let f = deferSum(arr[0])
    println(f())
}
