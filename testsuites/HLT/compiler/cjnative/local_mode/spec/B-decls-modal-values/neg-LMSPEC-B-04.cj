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

// neg-LMSPEC-B-04: The alias-chain escape is cut at the local? instance's member write
// Intent: Pin that writing a member (d1.c = c1) through a local?-mode instance is forbidden even when each piece is individually reachable, because the write would let a ~local object's field alias a region-bound value; acceptance turns this case red.
// Steps:
//   1. Declare: C holding x, D holding c with a local! ctor, f(c0: C @ ~local) holding d0: D @ local!, d1: D @ local? = d0, c1: C @ local? = c0.
//   2. Trigger: d1.c = c1 inside f.
//   3. Assert: compile must fail, scan "cannot assign to member of @local? value of non copy type".

class C { var x: String = "" }

class D {
    var c: C = C()
    init(this @ local!) { exclave { } }
}

func f(c0: C @ ~local) {
    let d0: D @ local! = D()
    let d1: D @ local? = d0
    let c1: C @ local? = c0
    d1.c = c1
}

main(): Int64 { f(C()); 0 }
