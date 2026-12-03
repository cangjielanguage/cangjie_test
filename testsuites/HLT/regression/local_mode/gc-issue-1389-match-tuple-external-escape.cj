/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f 2>&1 | compare %f
// ASSERT: scan cannot assign external @local!

// gc-issue-1389-match-tuple-external-escape: match over a tuple keeps the external @local! assignment check
// Intent: let i0: C @ local! = match ((e, e)) { case (a, _) => a } with e an external @local! parameter must be rejected, exactly like the direct assignment let i0: C @ local! = e: destructuring in a match pattern must not launder the external payload into an internal @local! slot. The match spelling compiling through turns this case red.
// Steps:
//   1. Declare: class C with exclave init(this @ local!); host(e: C @ local!): Unit binding let i0: C @ local! from match ((e, e)) { case (a, _) => a }.
//   2. Trigger: main builds c = C() @ local! and calls host(c).
//   3. Assert: compile-time rejection anchored on the external-assignment diagnostic; the direct spelling let i0: C @ local! = e is rejected with cannot assign external @local! to expression of ... type, so the match spelling must not be quieter.

class C {
    exclave init(this @ local!) {}
}

func host(e: C @ local!): Unit {
    let i0: C @ local! = match ((e, e)) { case (a, _) => a }
}

main(): Int64 {
    let c = C() @ local!
    host(c)
    return 0
}
