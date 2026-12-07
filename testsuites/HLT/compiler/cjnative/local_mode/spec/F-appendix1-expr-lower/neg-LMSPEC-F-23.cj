/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan no matching function declaration for function call 'get'

// neg-LMSPEC-F-23: An external optional chain cannot reach a this @local! method
// Intent: The desugared Some binding of an external @local! optional chain is @local?, and a this @local! method is unreachable from a @local? receiver, so p?.get() must be rejected. A regression that skips the desugared binding degradation turns this case red.
// Steps:
//   1. Declare: optional-chain desugaring with binding degradation against a this @local! method.
//   2. Trigger: f(p: ?L @local!) computes r = p?.get() with L.get(this @local!) and unwraps via match; main body empty.
//   3. Assert: compile-time rejection anchored on `no matching function declaration for function call 'get'` (compile stage).

class L {
    let v: Int64
    init(this @ local!, x: Int64) { exclave { v = x } }
    func get(this @local!): Int64 { return v }
}
func f(p: ?L @local!): Int64 {
    let r = p?.get()
    return match (r) {
        case Some(x) => x
        case None => -1
    }
}
main(): Int64 { 0 }

