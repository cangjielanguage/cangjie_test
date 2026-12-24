/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// Regression for https://gitcode.com/Cangjie/cangjie_compiler/issues/1474
// ArrayGetRefOpt (GetRefToArrayElem) rewrote the by-value array element read
// into an element reference and moved the field read after a call that
// overwrites the array element, so at -O2/-Os/-Oz the program silently
// observed the NEW value (999) instead of the value at argument-evaluation
// time (1).
// NOTE: this testcase fails on SDKs without the fix (O2 prints 999).
// The fix landed in cangjie_compiler main (692aa5b5) on 2026-12-19.
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: scan 1

struct Pair {
    var x: Int64
    var y: Int64
    init(x: Int64, y: Int64) {
        this.x = x
        this.y = y
    }
}

func overwrite(arr: Array<Pair>): Int64 {
    arr[0] = Pair(999, 888)
    return 0
}

func readX(p: Pair, dummy: Int64): Int64 {
    return p.x
}

main() {
    let arr = [Pair(1, 2)]
    println(readX(arr[0], overwrite(arr)))
}
