/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan invalid binary operator '+' on type 'Struct-S @local!' and 'Struct-S'

// neg-LMSPEC-F-26: A + operator with default this @~local is unreachable from a @local! receiver
// Intent: operator func + without a this specifier is this @~local; x + y with x: S @local! must be rejected. A regression that routes the local! receiver to the ~local operator turns this case red.
// Steps:
//   1. Declare: default-this operator reachability against a @local! receiver.
//   2. Trigger: S declares operator func +(o: S): S (no this specifier); f(x: S @local!, y: S) returns x + y; main body empty.
//   3. Assert: compile-time rejection anchored on `invalid binary operator '+' on type 'Struct-S @local!' and 'Struct-S'` (compile stage).

struct S {
    let v: Int64
    init(v: Int64) { this.v = v }
    operator func +(o: S): S { return S(this.v + o.v) }
}
func f(x: S @local!, y: S): S {
    return x + y
}
main(): Int64 { 0 }

