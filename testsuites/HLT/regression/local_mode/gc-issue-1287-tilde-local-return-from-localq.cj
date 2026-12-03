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
// ASSERT: scan GC1287-RUN

// gc-issue-1287-tilde-local-return-from-localq: a ~local expression returns from a T @ local? function
// A value of mode ~local satisfies a local? return type, so returning a C @ ~local local from a function
// declared to return C @ local? compiles and runs. Failure signal: if the return check falsely rejects
// the ~local leg again (for example with the internal-mode diagnostic), the compile fails and this
// case turns red.
// Steps:
//   1. Declare: function f(): C @ local? that builds w: C @ ~local = C(1) and returns it.
//   2. Trigger: call f() in main and reach the marker print.
//   3. Assert: run prints GC1287-RUN; mapped to the ASSERT scan line.
class C {
    var v: Int64
    init(x: Int64) { v = x }
}

func f(): C @ local? {
    let w: C @ ~local = C(1)
    return w
}

main(): Int64 {
    let _ = f()
    println("GC1287-RUN")
    return 0
}
