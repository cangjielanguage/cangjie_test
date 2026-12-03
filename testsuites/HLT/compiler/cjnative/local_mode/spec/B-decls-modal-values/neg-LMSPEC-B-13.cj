/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan cannot pass argument of external @local! to @local! parameter

// neg-LMSPEC-B-13: An external local! argument passed down to a local! parameter is rejected
// Intent: Pin that an external local! value is bound to the caller's region and must not be re-bound by passing it to another function's local! parameter, so take(x) from a function whose x is an external parameter fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: C with a local! ctor, take(c: C @ local!), caller(x: C @ local!).
//   2. Trigger: let r = take(x) inside caller.
//   3. Assert: compile must fail, scan "cannot pass argument of external @local! to @local! parameter".

class C {
    var v: Int64 = 0
    init(this @ local!, s: Int64) { exclave { v = s } }
}

func take(c: C @ local!): Int64 {
    exclave { c.v }
}

func caller(x: C @ local!) {
    let r = take(x)
    println(r)
}

main(): Int64 { 0 }
