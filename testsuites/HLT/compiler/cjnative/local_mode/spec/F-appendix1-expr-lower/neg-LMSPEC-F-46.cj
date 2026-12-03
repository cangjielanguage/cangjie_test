/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan expected 'Struct-B', found 'Struct-B @local!'

// neg-LMSPEC-F-46: A @local? field write outside the constructor and finalizer is rejected in methods
// Intent: The @local? field exemption requires obj = this and a constructor/finalizer site; assigning this.f = b inside a normal method must be rejected. A regression that extends the exemption to methods turns this case red.
// Steps:
//   1. Declare: the site-limited exemption for @local? field writes.
//   2. Trigger: Q with init(this @local?) { exclave { this.f = B() @local! } } (exempt) and meth(b: B @local!) { this.f = b } (must reject); main body empty.
//   3. Assert: compile-time rejection anchored on `expected 'Struct-B', found 'Struct-B @local!'` (compile stage).

struct B { var v: Int64 = 0; init(this @ local!) { exclave { } } }
class Q {
    var f: B
    init(this @local?) { exclave { this.f = B() @local! } }
    func meth(b: B @local!) {
        this.f = b
    }
}
main(): Int64 { 0 }

