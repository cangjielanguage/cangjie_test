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
// ASSERT: scan PASS-F-06

// TC-LMSPEC-F-06: Static members T.member are always ~local and usable
// Intent: T.member where T is a data type is always ~local: a static let of non-Copyable class type binds to a B @local? slot (@~local is a submode of @local?), and a static function reference can be taken and called. A regression that modes static members off their use site turns this case red.
// Steps:
//   1. Declare: the ~local rule for static member access; the body binds the static value to an @local? slot and calls the static function value.
//   2. Trigger: q: B @local? = S.sc; g = S.sf; g() must return 42.
//   3. Assert: the run prints PASS-F-06 with q.v=0 and g()=42.

class B { var v: Int64 = 0 }
class S {
    static let sc: B = B()
    static func sf(): Int64 { return 42 }
}
main(): Int64 {
    let q: B @local? = S.sc
    let g = S.sf
    println("PASS-F-06 ${q.v} ${g()}")
    0
}

