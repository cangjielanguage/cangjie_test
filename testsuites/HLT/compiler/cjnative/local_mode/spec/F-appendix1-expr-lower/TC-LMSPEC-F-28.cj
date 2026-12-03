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
// ASSERT: scan PASS-F-28

// TC-LMSPEC-F-28: An operator declared this @local? is reachable by operator syntax from a @local? receiver
// Intent: operator func + declared with this @local? must be reachable from a @local? receiver under the this-mode reachability rule, so a + b over S @local? values compiles and computes. A rejection of this modal-operator call turns this case red.
// Steps:
//   1. Declare: modal operator declaration and its reachability by operator syntax.
//   2. Trigger: S declares operator func +(this @local?, o: S @local?): S; a: S @local? = S(1), b: S @local? = S(2); c = a + b (expect v=3).
//   3. Assert: the run prints PASS-F-28 with c.v=3.

struct S {
    let v: Int64
    init(v: Int64) { this.v = v }
    operator func +(this @local?, o: S @local?): S { return S(this.v + o.v) }
}
main(): Int64 {
    let a: S @local? = S(1)
    let b: S @local? = S(2)
    let c = a + b
    println("PASS-F-28 ${c.v}")
    0
}

