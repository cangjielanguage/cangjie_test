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

// neg-LMSPEC-A-10: An internal local! value returned from a ~local return type is rejected
// Intent: Pin that a local! object created inside the function body cannot be returned — its lifetime ends with the function's region, and returning it is escape; acceptance turns this case red.
// Steps:
//   1. Declare: class NC with ~local and local! ctors, g(): NC @ ~local creating x: NC @ local! in its body.
//   2. Trigger: return x from g.
//   3. Assert: compile must fail, scan "found 'Class-NC @local!'".

class NC {
    var v: Int64 = 0
    init(this @ ~local) {}
    init(this @ local!) { exclave { super() } }
}
func g(): NC @ ~local {
    let x: NC @ local! = NC() @local!
    return x
}
main(): Int64 { 0 }
