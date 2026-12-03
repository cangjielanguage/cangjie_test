/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// ASSERT: scan PASS-E-22

// TC-LMSPEC-E-22: while and do-while accept arbitrary-mode conditions and bodies
// Intent: while and do-while accept a Bool condition of any mode (an external @local! parameter and @local? variables), arbitrary-mode bodies, and a for where clause of any mode. A regression that restricts loop condition modes turns this case red.
// Steps:
//   1. Declare: loop condition/body mode freedom; the body counts iterations and a where-filtered sum.
//   2. Trigger: probeExt(bExt: Bool @ local!) runs if (bExt) { n += 1 } then while (bExt) { n += 1; break } (expect 2); probeModes(bq: Bool @local?) runs a while loop three times (until n>2), a do-while once, and for (x in arr where x > 2) summing 3+4 (expect n=4, m=7, result 407).
//   3. Assert: the run prints PASS-E-22 exactly when r1 == 2 and r2 == 407.

func probeExt(bExt: Bool @ local!): Int64 {
    var n: Int64 = 0
    if (bExt) { n = n + 1 }
    while (bExt) { n = n + 1; break }
    return n
}

func probeModes(bq: Bool @ local?): Int64 {
    var n: Int64 = 0
    var b: Bool @ local? = bq
    while (b) {
        n = n + 1
        if (n > 2) { b = false }
    }
    var dw: Bool @ local? = bq
    do {
        n = n + 1
        dw = false
    } while (dw)
    let arr = [1, 2, 3, 4]
    var m: Int64 = 0
    for (x in arr where x > 2) { m = m + x }
    return n * 100 + m
}

main(): Int64 {
    let r1 = probeExt(true)
    let r2 = probeModes(true)
    if (r1 == 2 && r2 == 407) {
        println("PASS-E-22")
    } else {
        println("BAD-E-22")
    }
    return 0
}
