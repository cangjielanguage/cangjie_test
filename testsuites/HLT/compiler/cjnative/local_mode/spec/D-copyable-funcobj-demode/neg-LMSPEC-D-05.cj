/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan can only be used as a struct supertype

// neg-LMSPEC-D-05: Copyable used as a variable type is rejected
// Intent: Pin that Copyable may only appear as a struct supertype, an interface-extension supertype, or a generic upper bound — never as a variable's type — so let i: Copyable @ local! fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: struct S <: Copyable, a: S @ local!.
//   2. Trigger: let i: Copyable @ local! = a.
//   3. Assert: compile must fail, scan "can only be used as a struct supertype".

struct S <: Copyable {
    var x: Int64
    init(this @ ~local) { this.x = 1 }
}

func f(): Int64 {
    let a: S @ local! = S() @ local!
    let i: Copyable @ local! = a   // ERROR: Copyable is not a variable type
    return 1
}

main(): Int64 { 0 }
