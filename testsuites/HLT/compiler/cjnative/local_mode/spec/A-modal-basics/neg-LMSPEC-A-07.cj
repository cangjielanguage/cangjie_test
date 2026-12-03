/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan expected 'Class-NC @local!', found 'Class-NC'

// neg-LMSPEC-A-07: A ~local value assigned to a local! declaration is rejected
// Intent: Pin that T @ ~local is not a subtype of T @ local! for a non-Copyable class, so a ~local instance fails to bind to a local! variable; acceptance turns this case red.
// Steps:
//   1. Declare: class NC with ~local and local! ctors (non-Copyable, no free mode downgrade).
//   2. Trigger: let z: NC @ ~local = NC() then let q: NC @ local! = z.
//   3. Assert: compile must fail, scan "expected 'Class-NC @local!', found 'Class-NC'".

class NC {
    var v: Int64 = 0
    init(this @ ~local) {}
    init(this @ local!) { exclave { super() } }
}
func f() {
    let z: NC @ ~local = NC()
    let q: NC @ local! = z
}
main(): Int64 { 0 }
