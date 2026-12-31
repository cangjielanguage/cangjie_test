/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// EXEC: %compiler %cmp_opt -o %n.%suffix %f
// EXEC: %run %run_opt %n.%suffix %run_args 2>&1 | compare %f
// ASSERT: scan Caused by: Exception: E9
// ASSERT: scan Caused by: Exception: E0
// ASSERT: scan-not causedBy chain too deep

// Test description (issue #3061): a legitimate non-circular cause chain well
// below the 128-level cap is printed in full and never emits the stop marker.

func buildChain(depth: Int64): Exception {
    let root = Exception("E0")
    var prev = root
    var i: Int64 = 1
    while (i <= depth) {
        let cur = Exception("E${i}")
        cur.causedBy = prev
        prev = cur
        i++
    }
    return prev
}

main(): Int64 {
    let head = buildChain(10)
    head.printStackTrace()
    println("chain-10 done")
    return 0
}
