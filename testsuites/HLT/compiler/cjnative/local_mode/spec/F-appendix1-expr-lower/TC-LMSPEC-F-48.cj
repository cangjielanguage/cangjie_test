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
// ASSERT: scan PASS-F-48

// TC-LMSPEC-F-48: Whole-variable assignment legs for @local!, uncaptured and captured @local?, and Copyable
// Intent: Whole assignment rules: an internal @local! variable takes an internal right-hand side, an uncaptured @local? variable takes any-mode right-hand side, a captured @local? variable takes a ~local right-hand side, and a Copyable @local! Int64 takes any right-hand side. A regression in any leg turns this case red.
// Steps:
//   1. Declare: the whole-assignment leg matrix; the body performs one write per leg.
//   2. Trigger: x: B @local! = B() @local! then x = B() @local!; y: B @local? = B() then y = B() @local! (uncaptured); z: B @local? = B() then { => z = B() @ ~local }() (captured, ~local right side); n: Int64 @local! = 5 then n = 6.
//   3. Assert: the run prints PASS-F-48 with x.v=0, y.v=0 and n=6.

struct B { var v: Int64 = 0; init(this @ ~local) { } init(this @ local!) { exclave { } } }
main(): Int64 {
    var x: B @local! = B() @local!
    x = B() @local!
    var y: B @local? = B()
    y = B() @local!
    var z: B @local? = B()
    { => z = B() @ ~local }()
    var n: Int64 @local! = 5
    n = 6
    println("PASS-F-48 ${x.v} ${y.v} ${n}")
    0
}

