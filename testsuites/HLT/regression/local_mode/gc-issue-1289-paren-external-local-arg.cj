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

// gc-issue-1289-paren-external-local-arg: an external @local! argument wrapped in parentheses is rejected
// Parenthesizing an argument expression must not change its external @local! mode, so
// sink(((((((x))))))) with an external x is rejected exactly like the bare spelling. Failure signal:
// if the external-local check stops unwrapping ParenExpr layers again, the laundered call compiles
// and this case turns red.
// Steps:
//   1. Declare: function sink(c: N @local!) and function src(x: N @local!) holding the parenthesized call.
//   2. Trigger: compile the file; the call passes x through seven parenthesis layers.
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
