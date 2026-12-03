/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */


// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f 2>&1 | compare %f
// ASSERT: scan cannot jump out of an exclave expression

// gc-issue-1327-exclave-break-continue-rejected: break and continue inside an exclave body are rejected
// An exclave body is the end of its associated function body, so a break or continue inside it would
// jump across the exclave boundary and must be rejected inside a for loop body. Failure signal: if
// the jump statements inside exclave bodies become accepted again, the loop control flow escapes the
// exclave and this case turns red.
// Steps:
//   1. Declare: func fb with exclave { break } and func fc with exclave { continue }, both inside for loops.
//   2. Trigger: compile the file.
//   3. Assert: compilation fails with "cannot jump out of an exclave expression" for both spellings (compile stage); mapped to the EXEC-PIPE-1 scan line.
class P {
    var age: Int64
    init(this @ local!, a: Int64) { exclave { this.age = a } }
    func ageOf(this @ local?): Int64 { age }
}

func fb(a: P @ local!): Int64 {
    for (_ in 0..10) {
        exclave { break }
    }
    return 42
}

func fc(a: P @ local!): Int64 {
    for (_ in 0..10) {
        exclave { continue }
    }
    return 42
}

main(): Int64 {
    let rb = fb(P(1) @ local!)
    let rc2 = fc(P(1) @ local!)
    if (rb == 42 && rc2 == 42) { return 1 }
    println("rb=" + rb.toString() + " fc=" + rc2.toString())
    0
}
