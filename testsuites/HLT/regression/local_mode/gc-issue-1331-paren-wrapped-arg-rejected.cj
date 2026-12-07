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

// gc-issue-1331-paren-wrapped-arg-rejected: a paren-wrapped external local! argument passed to a local! parameter is rejected
// Wrapping the argument expression in parentheses must not wash an external @local! value into an
// internal one, so sink(((((((x))))))) is rejected like the bare spelling. Failure signal: if the
// external-local argument check stops looking through ParenExpr again, the wrapped call compiles and
// this case turns red.
// Steps:
//   1. Declare: sink(c: N @local!) and src(x: N @local!) holding the seven-layer parenthesized call.
//   2. Trigger: compile the file.
//   3. Assert: compilation fails with "cannot pass argument of external @local! to @local! parameter" (compile stage); mapped to the EXEC-PIPE-1 scan line.
class N {
    let v: Int64
    init(this @ ~local, v: Int64) { this.v = v }
    init(this @ local!, v: Int64) { exclave { this.v = v } }
}
func sink(c: N @local!): Unit { println(c.v) }
func src(x: N @local!): Unit {
    // bare spelling is rejected
    // sink(x)
    // the parenthesized spelling must be rejected as well
    sink(((((((x)))))))
}
main(): Int64 {
    0
}
