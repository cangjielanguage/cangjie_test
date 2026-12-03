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

// gc-issue-1294-match-paren-no-escape: parentheses around a match scrutinee do not escape the local check
// Wrapping the matched expression in parentheses must not hide it from the local mode check, so the
// assignment b.field = D() @ local! inside the match arm is rejected no matter how many paren layers
// wrap the scrutinee. Failure signal: if the check stops seeing through ParenExpr again, the assignment
// compiles, the external local! value escapes and this case turns red.
// Steps:
//   1. Declare: func f(p: C @ local!) matching ((((p)))) and assigning D() @ local! to b.field in the arm.
//   2. Trigger: compile the file.
//   3. Assert: compilation fails with "cannot assign to member of @local? value of non copy type outside its constructor and finalizer" (compile stage); mapped to the EXEC-PIPE-1 scan line.
class D {
    public init(this @ local!) { exclave {} }
}
class C {
    var field: D
    public init(this @ local!) { exclave { field = D() @ local! } }
}

func f(p: C @ local!): Int64 {
    match ((((p)))) {
        case b => b.field = D() @ local!
    }
    0
}

main(): Int64 { let _ = f(C() @ local!); 0 }
