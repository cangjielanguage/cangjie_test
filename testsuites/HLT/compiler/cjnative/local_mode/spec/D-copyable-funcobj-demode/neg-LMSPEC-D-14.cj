/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan found 'Class-KC @local!'

// neg-LMSPEC-D-14: A demode member initialized with a local! expression is rejected
// Intent: Pin that a demode let/var initializer must be ~local even when the class has other-mode constructors — demode let g: KC = mk() with mk(): KC @ local! fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: mk(): KC @ local! via exclave, class A with demode let g: KC = mk().
//   2. Trigger: the member declaration itself, compiled.
//   3. Assert: compile must fail, scan "found 'Class-KC @local!'".

class KC {
    let id: Int64
    init(this @ ~local, n: Int64) { this.id = n }
    init(this @ local!, n: Int64) { exclave { this.id = n } }
}

func mk(): KC @ local! {
    exclave { KC(5) @ local! }
}

class A {
    demode let g: KC = mk()   // the initializer must be ~local, but mk() is local!
    init(this @ local!) { exclave { } }
}

main(): Int64 { 0 }
