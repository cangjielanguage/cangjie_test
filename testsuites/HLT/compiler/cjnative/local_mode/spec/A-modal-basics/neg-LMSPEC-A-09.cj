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

// neg-LMSPEC-A-09: An external local! parameter assigned wholesale to a ~local variable is rejected
// Intent: Pin that a ~local variable can never receive a local! value, since the ~local variable may escape while the local! object's lifetime is bound to the caller's region; acceptance turns this case red.
// Steps:
//   1. Declare: class NC with ~local and local! ctors, function f(x: NC @ local!) with a ~local var z.
//   2. Trigger: z = x inside f — the caller-region-bound object assigned to the function's own ~local slot.
//   3. Assert: compile must fail, scan "found 'Class-NC @local!'".

class NC {
    var v: Int64 = 0
    init(this @ ~local) {}
    init(this @ local!) { exclave { super() } }
}
func f(x: NC @ local!) {
    var z: NC @ ~local = NC()
    z = x
}
main(): Int64 { 0 }
