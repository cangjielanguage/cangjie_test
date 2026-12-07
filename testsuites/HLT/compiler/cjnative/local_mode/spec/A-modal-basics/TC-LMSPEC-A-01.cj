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
// ASSERT: scan LMSPEC-A-01-PASS
// ASSERT: scan-not LMSPEC-A-01-FAIL

// TC-LMSPEC-A-01: The three local-axis spellings, the unlabeled default, and modal annotations on tuple/paren/Option-prefix shapes
// Intent: Pin that String @ ~local, @ local?, and @ local! all bind and read back, that a bare String binds as the default ~local form, and that a tuple, a parenthesized, and an Option-prefix datatype each carry a modal annotation; any spelling rejected or any value mismatch turns the case red.
// Steps:
//   1. Declare: modal-typed locals in one function; assertion by equality over every binding printing a PASS/FAIL marker (compiling alone proves nothing).
//   2. Trigger: String @ ~local = "tilde", String @ local? = "quest", String @ local! = "bang", unlabeled String = "default", (Int64, String) @ local? = (1, "tuple"), (String) @ ~local = "paren", ?String @ local? = Some("opt").
//   3. Assert: scan LMSPEC-A-01-PASS; scan-not LMSPEC-A-01-FAIL — a/b/c/d equal their literals, t[0]==1 and t[1]=="tuple", p=="paren", the Some payload equals "opt".

func f() {
    let a: String @ ~local = "tilde"
    let b: String @ local? = "quest"
    let c: String @ local! = "bang"
    let d: String = "default"
    let t: (Int64, String) @ local? = (1, "tuple")
    let p: (String) @ ~local = "paren"
    let o: ?String @ local? = Some("opt")
    var ok = a == "tilde" && b == "quest" && c == "bang" && d == "default"
    ok = ok && t[0] == 1 && t[1] == "tuple" && p == "paren"
    if (let Some(s) <- o) {
        ok = ok && s == "opt"
    } else {
        ok = false
    }
    if (ok) {
        println("LMSPEC-A-01-PASS")
    } else {
        println("LMSPEC-A-01-FAIL")
    }
}
main(): Int64 { f(); 0 }
