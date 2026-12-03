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
// ASSERT: scan PASS-E-31

// TC-LMSPEC-E-31: A @local? array literal allocated inside a try body compiles and reads
// Intent: The try body accepts statements of any mode, so a @local? Array<C> literal constructed and indexed inside the try body is legal. A regression that rejects @local? array allocation inside try turns this case red.
// Steps:
//   1. Declare: try-body mode freedom over array literals; the body builds and reads the array inside try.
//   2. Trigger: try { let a: Array<C> @local? = [C(), C()]; log = a[0].v + a[1].v } catch (_: Exception) { }.
//   3. Assert: the run prints PASS-E-31 exactly when log == 2.

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

main(): Int64 {
    var log: Int64 = 0
    try {
        let a: Array<C> @ local? = [C(), C()]
        log = a[0].v + a[1].v
    } catch (_: Exception) { }
    if (log == 2) {
        println("PASS-E-31")
    } else {
        println("BAD-E-31")
    }
    return 0
}
