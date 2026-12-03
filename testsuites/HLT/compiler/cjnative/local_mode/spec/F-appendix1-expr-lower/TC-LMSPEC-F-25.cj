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
// ASSERT: scan PASS-F-25

// TC-LMSPEC-F-25: Arithmetic operators admit modal operands with declared-result modes
// Intent: Arithmetic resolves through operator declarations and Copyable integer operands of any mode are admitted (a + b * 2 - 1 over @local!/@local? Int64); a non-Copyable struct's operator func + with default this is reachable from a ~local receiver. A regression in either surface turns this case red.
// Steps:
//   1. Declare: arithmetic admission over modal Copyable operands and member operator reachability; the body computes both.
//   2. Trigger: f(a: Int64 @local!, b: Int64 @local?) returns a + b * 2 - 1 (expect 10 for 3, 4); S(1) + S(2) via operator func +(o: S) gives v=3.
//   3. Assert: the run prints PASS-F-25 with f=10 and z.v=3.

struct S {
    let v: Int64
    init(v: Int64) { this.v = v }
    operator func +(o: S): S { return S(this.v + o.v) }
}
func f(a: Int64 @local!, b: Int64 @local?): Int64 {
    return a + b * 2 - 1
}
main(): Int64 {
    let a: Int64 @local! = 3
    let b: Int64 @local? = 4
    let x = S(1)
    let y = S(2)
    let z = x + y
    println("PASS-F-25 ${f(a, b)} ${z.v}")
    0
}

