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
// ASSERT: scan LMSPEC-B-13-PASS

// TC-LMSPEC-B-13: A non-Copyable local! optional parameter's default is evaluated per call in the active region
// Intent: Pin that the default expression of a non-Copyable local! optional parameter runs on every call that omits it (wrapped in exclave semantics), producing a fresh object each time — two calls yield distinct values and increment a global counter twice; a shared default or wrong count turns the case red.
// Steps:
//   1. Declare: global gcount, class C with a local! ctor tagging v, mkC() bumping gcount inside exclave, f(c!: C @ local! = mkC()); assertion by comparing both call results and the counter.
//   2. Trigger: a = f() and b = f() with no argument.
//   3. Assert: scan LMSPEC-B-13-PASS — a==1, b==2, gcount==2; the FAIL branch prints a/b/count and returns 1.

var gcount: Int64 @ ~local = 0

class C {
    var v: Int64 = 0
    init(this @ local!, s: Int64) { exclave { v = s } }
}

func mkC(): C @ local! {
    exclave {
        gcount = gcount + 1
        let c: C @ local! = C(gcount)
        c
    }
}

func f(c!: C @ local! = mkC()): Int64 {
    exclave { c.v }
}

main(): Int64 {
    let a = f()
    let b = f()
    if (a == b || gcount != 2) {
        println("LMSPEC-B-13-FAIL a=${a} b=${b} count=${gcount}")
        return 1
    }
    println("LMSPEC-B-13-PASS a=${a} b=${b} count=${gcount}")
    0
}
