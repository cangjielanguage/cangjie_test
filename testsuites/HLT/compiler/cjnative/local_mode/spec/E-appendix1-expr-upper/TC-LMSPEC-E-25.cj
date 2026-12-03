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
// ASSERT: scan PASS-E-25

// TC-LMSPEC-E-25: try, catch, and finally bodies each accept arbitrary-mode statements
// Intent: The try body (b1), catch body (b2) and finally body (b3) each accept statements of any mode: one program places an internal @local! statement in b1, a @local? statement in b2 and a plain statement in b3. A regression that restricts any block's mode turns this case red.
// Steps:
//   1. Declare: per-block mode freedom in try expressions; the body accumulates a log across the blocks.
//   2. Trigger: try { let x: C @local! = C() @local!; log += x.v } catch (e: Exception) { let q: C @local? = C(); log += sinkQ(q) } finally { log += 100 }; the try body runs (log=7), the catch is skipped, finally adds 100.
//   3. Assert: the run prints PASS-E-25 exactly when log == 107.

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

func sinkQ(c: C @ local?): Int64 { return c.v }

main(): Int64 {
    var log: Int64 = 0
    try {
        let x: C @ local! = C() @ local!
        log = log + x.v
    } catch (e: Exception) {
        let q: C @ local? = C()
        log = log + sinkQ(q)
    } finally {
        log = log + 100
    }
    if (log == 107) {
        println("PASS-E-25")
    } else {
        println("BAD-E-25")
    }
    return 0
}
