/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan found 'Class-NC2 @local!'

// neg-LMSPEC-A-14: An internal local! instance's field assigned to a ~local slot is rejected
// Intent: Pin that modes are deep — reading c.x from a local! instance yields NC2 @ local!, which is not a subtype of NC2 @ ~local for the non-Copyable NC2 — so the field read fails to bind to a ~local variable; acceptance turns this case red.
// Steps:
//   1. Declare: NC2 with ~local and local! ctors, NC holding x: NC2 with dual-mode ctors.
//   2. Trigger: let c: NC @ local! = NC() @local! then let z: NC2 @ ~local = c.x.
//   3. Assert: compile must fail, scan "found 'Class-NC2 @local!'".

class NC2 {
    var n: Int64 = 7
    init(this @ ~local) {}
    init(this @ local!) { exclave { super() } }
}
class NC {
    var x: NC2
    init(this @ ~local) { this.x = NC2() }
    init(this @ local!) { exclave { super(); this.x = NC2() } }
}
func f() {
    let c: NC @ local! = NC() @local!
    let z: NC2 @ ~local = c.x
}
main(): Int64 { 0 }
