/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan expected 'Class-B @local!', found 'Class-B'

// neg-LMSPEC-F-07: A static member read is ~local and rejected at an @local! parameter
// Intent: T.member is always ~local, so passing the static let S.sc to sinkL(b: B @local!) must be rejected. A regression that modes the static read with the use site turns this case red.
// Steps:
//   1. Declare: static member ~local typing against an @local! call rule.
//   2. Trigger: r = sinkL(S.sc) with sinkL(b: B @local!).
//   3. Assert: compile-time rejection anchored on `expected 'Class-B @local!', found 'Class-B'` (compile stage).

class B { var v: Int64 = 0 }
class S {
    static let sc: B = B()
}
func sinkL(b: B @local!): Int64 { return b.v }
main(): Int64 {
    let r = sinkL(S.sc)
    0
}

