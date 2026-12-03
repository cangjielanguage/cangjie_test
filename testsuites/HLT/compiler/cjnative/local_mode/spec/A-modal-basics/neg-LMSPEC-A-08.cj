/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan found 'Class-NC @local?'

// neg-LMSPEC-A-08: A local? value assigned to a ~local variable is rejected
// Intent: Pin that T @ local? is only a supertype, not a subtype — it constrains usage and never widens — so a local? alias fails to bind to a ~local variable; acceptance turns this case red.
// Steps:
//   1. Declare: class NC with ~local and local! ctors, parameter p: NC @ local!.
//   2. Trigger: let w: NC @ local? = p then let z: NC @ ~local = w.
//   3. Assert: compile must fail, scan "found 'Class-NC @local?'".

class NC {
    var v: Int64 = 0
    init(this @ ~local) {}
    init(this @ local!) { exclave { super() } }
}
func f(p: NC @ local!) {
    let w: NC @ local? = p
    let z: NC @ ~local = w
}
main(): Int64 { 0 }
