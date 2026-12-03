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
// ASSERT: scan PASS-C02-A
// ASSERT: scan PASS-C02-B
// ASSERT: scan-not FAIL

// TC-LMSPEC-C-02: exclave as a tail expression — the associated function's region ends first, the block's tail value is the return, and statements after the exclave never run
// Intent: Pin that an exclave in tail position evaluates its block after ending the current function region, hands the block's tail value to the caller, and makes any statement following the exclave unreachable; a wrong return value or a post-exclave statement executing turns the case red.
// Steps:
//   1. Declare: global postRan counter, K2 dual-mode, regionEnd(sink: K2 @local!): K2 @local! whose exclave yields K2(7) and is followed by postRan = 1; assertion by the returned field and the counter.
//   2. Trigger: regionEnd(s) from main with s: K2 @local!.
//   3. Assert: scan PASS-C02-A and PASS-C02-B; scan-not FAIL — re.v==7 and postRan==0.

class K2 {
    var v: Int64
    init(this @ ~local, t: Int64) { this.v = t }
    init(this @ local!, t: Int64) { exclave { this.v = t } }
}

var postRan: Int64 = 0

func regionEnd(sink: K2 @local!): K2 @local! {
    exclave {
        let r: K2 @local! = K2(7) @ local!
        r
    }
    postRan = 1
    return sink
}

main(): Int64 {
    let s: K2 @local! = K2(2) @ local!
    let re: K2 @local! = regionEnd(s)
    if (re.v == 7) {
        println("PASS-C02-A")
    } else {
        println("FAIL-C02-A re.v=${re.v}")
        return 1
    }
    if (postRan == 0) {
        println("PASS-C02-B")
        return 0
    }
    println("FAIL-C02-B postRan=${postRan}")
    return 1
}
