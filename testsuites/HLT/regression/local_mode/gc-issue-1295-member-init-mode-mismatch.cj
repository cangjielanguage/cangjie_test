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
// ASSERT: scan expected 'Class-C @local!'

// gc-issue-1295-member-init-mode-mismatch: a member initializer producing a ~local value under a local!-only class is rejected
// When class D provides only a this @ local! constructor, member c must be constructed in local! mode,
// so the initializer var c: C = mk() whose mk() returns a plain ~local C cannot type-check. Failure
// signal: if the member initializer stops being checked against the constructor-dictated mode again,
// the initializer compiles and this case turns red.
// Steps:
//   1. Declare: class C with a ~local and a local! constructor, mk(): C, and class D with only init(this @ local!) and member var c: C = mk().
//   2. Trigger: compile the file.
//   3. Assert: compilation fails with "mismatched types" expecting 'Class-C @local!' (compile stage); mapped to the EXEC-PIPE-1 scan lines.
class C {
    init() { }
    init(this @ local!) { exclave { } }
}
func mk(): C { C() }
class D {
    var c: C = mk()
    init(this @ local!) { exclave { } }
}
main(): Int64 {
    let d: D @ local! = D() @ local!
    0
}
