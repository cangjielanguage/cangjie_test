/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan found 'Class-NC @local!'

// neg-LMSPEC-A-06: An internal local! value assigned to a ~local variable is rejected
// Intent: Pin that T @ local! is not a subtype of T @ ~local for a non-Copyable class, so a local! instance born from the local! constructor fails to bind to a ~local variable; acceptance turns this case red.
// Steps:
//   1. Declare: class NC with ~local and local! ctors (non-Copyable, no free mode downgrade).
//   2. Trigger: let xi: NC @ local! = NC() @local! then let z: NC @ ~local = xi.
//   3. Assert: compile must fail, scan "found 'Class-NC @local!'" within the mismatched-types diagnostic.

class NC {
    var v: Int64 = 0
    init(this @ ~local) {}
    init(this @ local!) { exclave { super() } }
}
func f() {
    let xi: NC @ local! = NC() @local!
    let z: NC @ ~local = xi
}
main(): Int64 { 0 }
