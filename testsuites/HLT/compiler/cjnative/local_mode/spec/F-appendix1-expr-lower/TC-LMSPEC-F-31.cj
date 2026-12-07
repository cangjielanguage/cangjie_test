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
// ASSERT: scan PASS-F-31

// TC-LMSPEC-F-31: as keeps an internal operand's mode; is yields Bool @~local
// Intent: For e as T, an internal @local! operand yields Option<I> @local! (provable by the annotated slot), and the unwrapped value passes to an I @local! parameter; e is I yields Bool @~local. A regression that drops the operand mode or mis-types the is result turns this case red.
// Steps:
//   1. Declare: as-result mode preservation and is-result typing; the body binds both results to annotated slots.
//   2. Trigger: k = K(1) @local!; o: Option<I> @local! = k as I; match o { case Some(i) => r = takeI(i) with takeI(i: I @local!) (expect 1) }; c: Bool @~local = k is I (expect true).
//   3. Assert: the run prints PASS-F-31 with r=1 and c=true.

interface I { }
class K <: I {
    let v: Int64
    init(this @ local!, x: Int64) { exclave { v = x } }
}
func takeI(i: I @local!): Int64 { return 1 }
main(): Int64 {
    let k = K(1) @local!
    let o: Option<I> @local! = k as I
    var r: Int64 = 0
    match (o) {
        case Some(i) => r = takeI(i)
        case None => r = 0
    }
    let c: Bool @~local = k is I
    println("PASS-F-31 ${r} ${c}")
    0
}

