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
// ASSERT: scan GC1383_VAL=9 9

// gc-issue-1383-copyable-struct-method-binding: a @~local method of a @local! Copyable struct binds to a function value
// Intent: For s = S2() @local! where S2 <: Copyable, calling s.h() with h taking this @ ~local is legal, and taking the method reference let g = s.h must be legal the same way, so calling g() reads 9. A receiver that is callable but not referenceable turns this case red.
// Steps:
//   1. Declare: struct S2 <: Copyable with let v: Int64 set under a this @local! constructor and func h(this @ ~local): Int64.
//   2. Trigger: let s = S2() @local!; call s.h(); bind let g = s.h; call g().
//   3. Assert: compile succeeds and run prints GC1383_VAL=9 9 (both the direct call and the bound call read 9); a rejection of the method-reference binding fails the case.

struct S2 <: Copyable {
    let v: Int64
    init(this @local!) { exclave { this.v = 9 } }
    func h(this @ ~local): Int64 { return this.v }
}

main(): Int64 {
    let s = S2() @local!

    // direct call
    let g_ = s.h()

    // method reference binding
    let g = s.h
    let r = g()
    println("GC1383_VAL=${g_} ${r}")
    return 0
}
