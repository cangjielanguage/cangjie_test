/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan invalid binary operator '==' on type 'Class-NC @local!'

// neg-LMSPEC-F-30: A member == with default this @~local is unreachable from a @local! receiver
// Intent: operator func == without a this specifier is this @~local; x == y with x: NC @local! must be rejected. A regression that routes the local! receiver to the ~local operator turns this case red.
// Steps:
//   1. Declare: default-this equality operator reachability against a @local! receiver.
//   2. Trigger: NC declares operator func ==(o: NC): Bool (no this specifier); f(x: NC @local!, y: NC @local!) returns x == y; main body empty.
//   3. Assert: compile-time rejection anchored on `invalid binary operator '==' on type 'Class-NC @local!'` (compile stage).

class NC {
    let v: Int64
    init(this @ ~local, v: Int64) { this.v = v }
    operator func ==(o: NC): Bool { return v == o.v }
}
func f(x: NC @local!, y: NC @local!): Bool {
    return x == y
}
main(): Int64 { 0 }

