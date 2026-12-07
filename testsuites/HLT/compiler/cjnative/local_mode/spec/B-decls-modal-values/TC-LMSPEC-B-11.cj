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
// ASSERT: scan LMSPEC-B-11-PASS

// TC-LMSPEC-B-11: A nested function with an explicit @ local? descriptor capturing a local? variable
// Intent: Pin that a nested function may carry the @ local? mode descriptor and capture a local?-mode local variable, with the call executing correctly; rejection of the descriptor or the capture, or the run failing to reach the printed marker, turns this case red.
// Steps:
//   1. Declare: g() holding x: C @ local? and @ local? func f1() capturing x through use(c: C @ local?); assertion by the call result.
//   2. Trigger: f1() inside g, then g() from main.
//   3. Assert: scan LMSPEC-B-11-PASS.

class C { var v: Int64 = 0 }

func use(c: C @ local?): Int64 { c.v }

func g() {
    let x: C @ local? = C()
    @ local? func f1() {
        let _ = use(x)
    }
    f1()
}

main(): Int64 {
    g()
    println("LMSPEC-B-11-PASS")
    0
}
