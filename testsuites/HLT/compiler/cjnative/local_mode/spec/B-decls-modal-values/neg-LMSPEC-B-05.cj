/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan cannot assign

// neg-LMSPEC-B-05: Member write through a local? struct instance is rejected
// Intent: Pin that the local? member-write ban applies to value-type instances too and to Copyable member fields — the ban attaches to the instance, not the member's type — so b.x = 42 on an S @ local? fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: struct S { var x: Int64 }, f(p: S @ ~local) holding b: S @ local? = p.
//   2. Trigger: b.x = 42 inside f.
//   3. Assert: compile must fail, scan "cannot assign".

struct S { var x: Int64 = 0 }

func f(p: S @ ~local) {
    let b: S @ local? = p
    b.x = 42
    println(b.x)
}

main(): Int64 { f(S()); 0 }
