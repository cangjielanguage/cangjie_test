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
// ASSERT: scan GC1310=22

// gc-issue-1310-branch-join-localq: if-else branches of local! and ~local join to local?
// Joining a local! arm and a ~local arm of a Copyable struct must produce local? (the mode union), so
// the joined value dispatches to the local? overload pick() = 22. Failure signal: if the join starts
// erasing the mode to ~local again, the local! overload wins, the run prints 11 and this case turns
// red.
// Steps:
//   1. Declare: struct K with pick(this @ ~local) = 11 and pick(this @ local?) = 22; a and b at local! and ~local.
//   2. Trigger: let v = if (cond()) { a } else { b } and call v.pick().
//   3. Assert: run prints GC1310=22; mapped to the ASSERT scan line.
struct K <: Copyable {
    func pick(this @ ~local): Int64 { 11 }
    func pick(this @ local?): Int64 { 22 }
}
func cond(): Bool { true }
main(): Unit {
    let a: K @local! = K()
    let b: K @~local = K()
    let v = if (cond()) { a } else { b }
    println("GC1310=${v.pick()}")
}
