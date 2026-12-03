/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f 2>&1 | compare %f
// ASSERT: scan mismatched types

// gc-issue-1376-generic-extend-copyable-scope: extend on one instantiation must not make sibling instantiations Copyable
// Intent: extend SG<A> <: Copyable makes SG<A> copyable, not every SG<T>: binding an SG<C> @local? value into an SG<C> @local! slot must stay rejected because C is not Copyable. A judgment that lets the sibling instantiation copy through turns this case red.
// Steps:
//   1. Declare: generic struct SG<T>; struct A <: Copyable; class C (not Copyable); extend SG<A> <: Copyable.
//   2. Trigger: let q: SG<C> @local? = SG<C>(C()); then let b: SG<C> @local! = q.
//   3. Assert: compile-time rejection anchored on the mismatched-types diagnostic; the same copy without the extend clause is rejected with the same diagnostic, so the extend must not widen the Copyable judgment.

class C {
    var z: Int64 = 0
}
struct SG<T> {
    var x: T
    init(v: T) { x = v }
}
struct A <: Copyable {
    var i: Int64
    init(v: Int64) { i = v }
}
// only SG<A> is Copyable through the extend below
extend SG<A> <: Copyable {}
main(): Int64 {
    let a = A(5)
    let ok = SG<A>(a)
    // SG<C> is not Copyable, so this copy must be rejected
    let q: SG<C> @local? = SG<C>(C())
    let b: SG<C> @local! = q
    return 0
}
