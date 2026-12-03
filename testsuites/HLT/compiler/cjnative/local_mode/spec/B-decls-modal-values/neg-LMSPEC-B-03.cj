/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan cannot assign to member of @local? value of non copy type

// neg-LMSPEC-B-03: Member write through a local? class instance is rejected
// Intent: Pin that assignment to an instance member variable of a local?-mode non-Copyable instance is generally forbidden — otherwise a local! string would escape through the alias — so b.x = s1 on a C @ local? fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: class C { var x: String }, f(p: C @ ~local) holding s1: String @ local? and b: C @ local? = p.
//   2. Trigger: b.x = s1 inside f.
//   3. Assert: compile must fail, scan "cannot assign to member of @local? value of non copy type".

class C { var x: String = "" }

func f(p: C @ ~local) {
    let s0: String @ local! = "S"
    let s1: String @ local? = s0
    let b: C @ local? = p
    b.x = s1
}

main(): Int64 { f(C()); 0 }
