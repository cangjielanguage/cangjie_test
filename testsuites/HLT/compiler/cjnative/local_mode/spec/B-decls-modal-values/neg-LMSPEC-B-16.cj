/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan cannot capture @local! variable 'x' in default parameter

// neg-LMSPEC-B-16: A local! optional parameter's default referencing a same-frame local! parameter is rejected
// Intent: Pin that a default-value expression must not reference a non-Copyable local!-mode parameter of the same frame, so y!: C @ local! = x alongside x!: C @ local! fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: C with a local! ctor, f(x!: C @ local!, y!: C @ local! = x).
//   2. Trigger: f(x: c) with the default taken.
//   3. Assert: compile must fail, scan "cannot capture @local! variable 'x' in default parameter".

class C {
    var v: Int64 = 0
    init(this @ local!) { exclave { } }
}

func f(x!: C @ local!, y!: C @ local! = x): Int64 {
    exclave { y.v }
}

main(): Int64 {
    let c: C @ local! = C()
    println(f(x: c))
    0
}
