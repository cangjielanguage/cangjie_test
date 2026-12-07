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
// ASSERT: scan PASS-F-22

// TC-LMSPEC-F-22: Optional chaining follows the desugared match binding rule
// Intent: p?.get() desugars to a match whose Some binding takes the selector's mode: a @local? receiver chains to a this @local? method, and an external @local! optional chains with the binding degraded to @local?, which still reaches a this @local? method. A regression in either leg turns this case red.
// Steps:
//   1. Declare: optional-chaining desugaring with the binding-mode law; the body runs both legs through match unwrapping.
//   2. Trigger: fext(p: ?L @local!) computes p?.get() over L.get(this @local?) and unwraps Some (a = L(5) @local! gives 5); floc(p: ?L @local?) likewise (b: ?L @local? = L(6) @local! gives 6).
//   3. Assert: the run prints PASS-F-22 with fext=5 and floc=6.

class L {
    let v: Int64
    init(this @ local!, x: Int64) { exclave { v = x } }
    func get(this @local?): Int64 { return v }
}
func fext(p: ?L @local!): Int64 {
    let r = p?.get()
    return match (r) {
        case Some(x) => x
        case None => -1
    }
}
func floc(p: ?L @local?): Int64 {
    let r = p?.get()
    return match (r) {
        case Some(x) => x
        case None => -1
    }
}
main(): Int64 {
    let a = L(5) @local!
    let b: ?L @local? = L(6) @local!
    println("PASS-F-22 ${fext(a)} ${floc(b)}")
    0
}

