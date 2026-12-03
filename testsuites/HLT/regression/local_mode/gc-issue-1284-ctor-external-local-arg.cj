/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */


// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f 2>&1 | compare %f
// ASSERT: scan cannot pass argument of external @local!

// gc-issue-1284-ctor-external-local-arg: an external @local! argument passed to a this @ ~local constructor is rejected
// The call law requires an argument with local! mode to be internal, and only this @ local?/local!
// constructors force an exclave body; a this @ ~local constructor is an ordinary call target, so the
// same rejection that applies to plain functions applies to it. Failure signal: if the call check
// exempts constructor calls again, the external local! value escapes through the constructor and
// this case turns red.
// Steps:
//   1. Declare: class C with a this @ ~local constructor taking T @ local!, plus an external T @ local! value in f.
//   2. Trigger: construct C(x) with the external @local! argument.
//   3. Assert: compilation fails with "cannot pass argument of external @local! to @local! parameter" (compile stage); mapped to the EXEC-PIPE-1 scan line.
class T { }
class C {
    init(a: T @ local!) {
    }
}

func f(x: T @ local!): Unit {
    let c = C(x)
}

main(): Int64 {
    0
}
