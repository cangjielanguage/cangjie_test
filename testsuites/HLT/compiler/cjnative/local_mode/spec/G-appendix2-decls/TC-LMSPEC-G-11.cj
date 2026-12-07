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
// ASSERT: scan LMSPEC-G-11-PASS p=42

// TC-LMSPEC-G-11: A struct instance property is declared with a modal type
// Intent: Instance member properties are declared with modal types (prop p: Int64 @ local?), and the getter's this mode equals the property's mode, so the getter may call this @local? members. A regression that rejects the modal property declaration or mis-modes the getter turns this case red.
// Steps:
//   1. Declare: modal instance property declaration with getter this-mode coupling.
//   2. Trigger: S11 { func inner(this @ local?): Int64 { 7 }; prop p: Int64 @ local? { get() { inner() * 0 + v } } } with v = 42; s: S11 @ local? = S11() reads s.p.
//   3. Assert: the run prints LMSPEC-G-11-PASS p=42 inner=7.

struct S11 {
    var v: Int64 = 42
    func inner(this @ local?): Int64 { 7 }
    prop p: Int64 @ local? {
        get() { inner() * 0 + v }
    }
}

main(): Int64 {
    let s: S11 @ local? = S11()
    let inner = s.inner()
    println("LMSPEC-G-11-PASS p=${s.p} inner=${inner}")
    0
}
