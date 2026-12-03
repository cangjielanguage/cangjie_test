/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan invalid binary operator '|>' on type 'Class-L'

// neg-LMSPEC-F-42: A ~local argument cannot enter an @local! parameter through |>
// Intent: x |> sinkL is the application sinkL(x); a ~local argument does not satisfy the @local! parameter call rule, so the pipeline spelling must be rejected. A regression that diverges the sugar from the call rule turns this case red.
// Steps:
//   1. Declare: pipeline sugar under the argument submode rule.
//   2. Trigger: x = L(1) (~local); r = x |> sinkL with sinkL(c: L @local!).
//   3. Assert: compile-time rejection anchored on `invalid binary operator '|>' on type 'Class-L'` (compile stage).

class L {
    let v: Int64
    init(this @ ~local, x: Int64) { v = x }
}
func sinkL(c: L @local!): Int64 { return c.v }
main(): Int64 {
    let x = L(1)
    let r = x |> sinkL
    println("${r}")
    0
}

