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
// ASSERT: scan LMSPEC-B-02-PASS

// TC-LMSPEC-B-02: Modal parameters and returns chained through function calls, plus a modal function-type variable
// Intent: Pin that modal-typed parameters and returns compose across a call chain f -> g -> h, that the function type (Box @ local?) -> Box @ ~local is bindable from a function name and callable, and that a ~local argument flows into a local? parameter; any link rejected or the run failing to reach the printed marker turns this case red.
// Steps:
//   1. Declare: g/h/f over Box with modal params/returns; assertion by the printed marker carrying both results (the compile-checked chain proves the typing).
//   2. Trigger: f(Box(1)) expecting out.v==4 via g then h; fv: (Box @ local?) -> Box @ ~local = g called with the same ~local argument expecting out2.v==2.
//   3. Assert: scan LMSPEC-B-02-PASS — out.v==4 and out2.v==2.

class Box {
    var v: Int64 = 0
    init(s: Int64) { v = s }
}

func g(x: Box @ local?): Box @ ~local {
    let b = Box(x.v + 1)
    b
}

func h(y: Box @ local?): Box @ ~local {
    let b = Box(y.v + 2)
    b
}

func f(a: Box @ local?): Box @ ~local {
    let u = g(a)
    let r = h(u)
    return r
}

main(): Int64 {
    let b0 = Box(1)
    let out = f(b0)
    let fv: (Box @ local?) -> Box @ ~local = g
    let out2 = fv(b0)
    println("LMSPEC-B-02-PASS ${out.v} ${out2.v}")
    0
}
