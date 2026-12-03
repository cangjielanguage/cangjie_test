/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan outside its constructor and finalizer

// neg-LMSPEC-F-47: A @local? field write inside a lambda nested in the constructor is rejected
// Intent: The constructor/finalizer exemption does not extend into lambdas, inner functions, or spawn nested in the constructor body; { => this.f = B() @local! }() inside the exclave must be rejected. A regression that leaks the exemption into nested lambda frames turns this case red.
// Steps:
//   1. Declare: the exemption boundary against lambdas nested in the constructor.
//   2. Trigger: Q with init(this @local?) { exclave { this.f = B() @local!; { => this.f = B() @local! }() } }; main body empty.
//   3. Assert: compile-time rejection anchored on `outside its constructor and finalizer` (compile stage).

struct B { var v: Int64 = 0; init(this @ local!) { exclave { } } }
class Q {
    var f: B
    init(this @local?) {
        exclave {
            this.f = B() @local!
            { => this.f = B() @local! }()
        }
    }
}
main(): Int64 { 0 }

