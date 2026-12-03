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
// ASSERT: scan LMSPEC-A-06-PASS
// ASSERT: scan-not LMSPEC-A-06-FAIL

// TC-LMSPEC-A-06: A property declaration typed with a modal type
// Intent: Pin that prop p: Int64 @ local? is a legal declaration and the getter's value reads back through the property; rejection or a wrong value turns the case red.
// Steps:
//   1. Declare: class Q with prop p: Int64 @ local? { get() { 7 } }; assertion by comparing the read value.
//   2. Trigger: q.p on a fresh Q().
//   3. Assert: scan LMSPEC-A-06-PASS; scan-not LMSPEC-A-06-FAIL — q.p==7.

class Q {
    prop p: Int64 @ local? {
        get() { 7 }
    }
}
func f() {
    let q = Q()
    let ok = q.p == 7
    if (ok) {
        println("LMSPEC-A-06-PASS")
    } else {
        println("LMSPEC-A-06-FAIL")
    }
}
main(): Int64 { f(); 0 }
