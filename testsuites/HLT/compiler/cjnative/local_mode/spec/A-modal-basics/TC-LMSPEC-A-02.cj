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
// ASSERT: scan LMSPEC-A-02-PASS
// ASSERT: scan-not LMSPEC-A-02-FAIL

// TC-LMSPEC-A-02: Modal annotations on function-type positions — declared function types, lambda parameters, nested-function parameters and returns
// Intent: Pin that the function type (String @ local?) -> String @ ~local is itself well-formed, that a lambda parameter and a nested function's parameter and return may carry modal annotations, and that calls through every form compute correct values; rejection of any form or a wrong call result turns the case red.
// Steps:
//   1. Declare: apply(g: (String @ local?) -> String @ ~local, s: String @ local?): String @ ~local and a nested inner with modal param/return; assertion by comparing call results (compiling alone proves nothing).
//   2. Trigger: bind lambda { s: String @ local? => ... } to a variable of the modal function type; call apply(h, "a") expecting "h" and inner("n") expecting "inner".
//   3. Assert: scan LMSPEC-A-02-PASS; scan-not LMSPEC-A-02-FAIL — r1=="h" and r2=="inner".

func apply(g: (String @ local?) -> String @ ~local, s: String @ local?): String @ ~local {
    g("apply")
}
func f() {
    let h: (String @ local?) -> String @ ~local = { s: String @ local? => let n = s.size; "h" }
    func inner(x: String @ local?): String @ ~local { let n = x.size; "inner" }
    let r1 = apply(h, "a")
    let r2 = inner("n")
    if (r1 == "h" && r2 == "inner") {
        println("LMSPEC-A-02-PASS")
    } else {
        println("LMSPEC-A-02-FAIL")
    }
}
main(): Int64 { f(); 0 }
