/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */


// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f 2>&1 | compare %f
// ASSERT: scan cannot assign to member of @local? value of non copy type

// gc-issue-1344-copyable-lhs-decl-type: a Copyable right-hand side does not exempt an assignment whose left value declared type is not Copyable
// The Copyable assign exemptions key on the left value declared type, not on the right-hand value
// type; Holder.f is declared as I (not Copyable), so h.f = S() @ local! is rejected even though S is
// Copyable. Failure signal: if the check starts reading the exemption from the right value again, the
// assignment compiles and this case turns red.
// Steps:
//   1. Declare: struct S <: I & Copyable and class Holder with var f: I; w2 assigns S() @ local! to h.f.
//   2. Trigger: compile the file.
//   3. Assert: compilation fails with "cannot assign to member of @local? value of non copy type outside its constructor and finalizer" (compile stage); mapped to the EXEC-PIPE-1 scan line.
interface I {}
struct S <: I & Copyable {
    var v: Int64 = 0
    exclave init(this @ local!) {}
}

class Holder {
    var f: I
    exclave init(this @ local!) {
        f = S() @ local!
    }
}

func w2(h: Holder @ local?) {
    h.f = S() @ local!
}

main(): Int64 {
    let h = Holder()
    w2(h)
    0
}
