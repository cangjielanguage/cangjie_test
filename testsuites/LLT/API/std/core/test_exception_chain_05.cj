/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// EXEC: %compiler %cmp_opt -o %n.%suffix %f
// EXEC: %run %run_opt %n.%suffix %run_args 2>&1 | compare %f
// ASSERT: scan selfref survived
// ASSERT: scan Caused by: Exception: E002
// ASSERT: scan causedBy chain too deep, printing stopped
// ASSERT: scan-not Caused by: Exception: E001
// ASSERT: scan-not Caused by: Exception: E000

// Test description (issue #3061): boundary behavior of the causedBy chain
// depth cap. A self-referencing chain and a 129-level chain are both bounded:
// at most 128 exception nodes are printed (E129 at depth 0 .. E002 at depth
// 127) and the stop marker is printed in place of the 129th node (E001 at
// depth 128); E000 is never reached. Node names are zero-padded so that
// single-line substring assertions cannot cross-match (E1 vs E10).

func nodeName(i: Int64): String {
    if (i < 10) { return "E00${i}" }
    if (i < 100) { return "E0${i}" }
    return "E${i}"
}

func buildChain(depth: Int64): Exception {
    let root = Exception(nodeName(0))
    var prev = root
    var i: Int64 = 1
    while (i <= depth) {
        let cur = Exception(nodeName(i))
        cur.causedBy = prev
        prev = cur
        i++
    }
    return prev
}

main(): Int64 {
    // case1: self-referencing chain
    let s = Exception("self")
    s.causedBy = s
    s.printStackTrace()
    println("selfref survived")

    // case2: 129-level chain - nodes E129..E002 printed (128 nodes), stop
    // marker in place of E001 (depth 128), E000 unreachable
    let head = buildChain(129)
    head.printStackTrace()
    println("chain-129 done")
    return 0
}
