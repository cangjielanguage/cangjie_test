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
// ASSERT: scan LMSPEC-B-14-PASS

// TC-LMSPEC-B-14: Optional parameter defaults for ~local and Copyable modes evaluated in a temporary region
// Intent: Pin that a ~local non-Copyable default (a function call), a Copyable local? default (a literal), and a ~local literal default are all legal optional-parameter defaults and the calls compute their values; rejection of any default form or the run failing to reach the printed marker turns this case red.
// Steps:
//   1. Declare: f(a!: C @ ~local = mkC()), g(x!: Int64 @ local? = 5), h(y!: String @ ~local = "s"); assertion by the three call results.
//   2. Trigger: f(), g(), h() with no arguments.
//   3. Assert: scan LMSPEC-B-14-PASS — results 0, 5, "s".

class C { var v: Int64 = 0 }

func mkC(): C @ ~local {
    return C()
}

func f(a!: C @ ~local = mkC()): Int64 { a.v }

func g(x!: Int64 @ local? = 5): Int64 { x }

func h(y!: String @ ~local = "s"): String { y }

main(): Int64 {
    println("LMSPEC-B-14-PASS ${f()} ${g()} ${h()}")
    0
}
