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
// ASSERT: scan found 'Class-C @local!'

// gc-issue-1290-exclave-block-last-expr-type: an exclave block last expression violating the target mode is rejected
// The exclave convention requires the exclave body last expression type to be a subtype of the mode
// surface of the enclosing body, so binding exclave { a } with an internal a: C @ local! to a
// C @ local? let is a compile error. Failure signal: if the exclave block last expression goes
// unchecked again, the binding compiles and g5 returns garbage and this case turns red.
// Steps:
//   1. Declare: function g5(a: C @ local!): Int64 containing the binding let x: C @ local? = exclave { a }.
//   2. Trigger: compile the file.
//   3. Assert: compilation fails with "mismatched types" naming 'Class-C @local!' (compile stage); mapped to the EXEC-PIPE-1 scan lines.
class C {
    public var v: Int64 = 1
    init(this @ ~local) {}
    exclave init(this @ local!) {}
}

func g5(a: C @ local!): Int64 {
    let x: C @ local? = exclave { a }
    return x.v
}

main(): Int64 {
    let c = C() @local!
    c.v = 555
    println("g5=${g5(c)}")
    0
}
