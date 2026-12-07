/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// ASSERT: scan PASS-F-44

// TC-LMSPEC-F-44: @local? field writes are exempt in the constructor and finalizer of this
// Intent: For a @local? non-Copyable field, obj.field = e with an arbitrary-mode right-hand side is allowed only when obj is this and the assignment happens inside a constructor or finalizer; both exemption sites compile. A regression that rejects either site turns this case red.
// Steps:
//   1. Declare: the constructor/finalizer exemption for @local? field writes; the body builds two classes exercising both sites.
//   2. Trigger: Q1 with init(this @local?) { exclave { this.f = B() @local! } }; Q2 adds ~init(this @local?) { this.f = B() @local! }; main binds q1: Q1 @local? = Q1() and q2: Q2 @local? = Q2().
//   3. Assert: the run prints PASS-F-44.

struct B { var v: Int64 = 0; init(this @ local!) { exclave { } } }
class Q1 {
    var f: B
    init(this @local?) { exclave { this.f = B() @local! } }
}
class Q2 {
    var f: B
    init(this @local?) { exclave { this.f = B() @local! } }
    ~init(this @local?) {
        this.f = B() @local!
    }
}
main(): Int64 {
    let q1: Q1 @local? = Q1()
    let q2: Q2 @local? = Q2()
    println("PASS-F-44")
    0
}

