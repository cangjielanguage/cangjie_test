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
// ASSERT: scan PASS-F-41

// TC-LMSPEC-F-41: Pipeline |> applies the function under the same argument rule as a direct call
// Intent: x |> sinkL is sugar for the application sinkL(x); an internal @local! argument satisfies the @local! parameter call rule in both spellings with the same value. A regression that diverges the sugar from the direct call turns this case red.
// Steps:
//   1. Declare: pipeline sugar equivalence with the direct call; the body computes both forms.
//   2. Trigger: x = L(5) @local!; r1 = x |> sinkL (expect 5); r2 = sinkL(x) (expect 5).
//   3. Assert: the run prints PASS-F-41 with r1=5 and r2=5.

class L {
    let v: Int64
    init(this @ local!, x: Int64) { exclave { v = x } }
}
func sinkL(c: L @local!): Int64 { return c.v }
main(): Int64 {
    let x = L(5) @local!
    let r1 = x |> sinkL
    let r2 = sinkL(x)
    println("PASS-F-41 ${r1} ${r2}")
    0
}

