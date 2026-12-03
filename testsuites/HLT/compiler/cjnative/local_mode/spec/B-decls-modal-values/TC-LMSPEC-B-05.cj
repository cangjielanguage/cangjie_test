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
// ASSERT: scan LMSPEC-B-05-PASS

// TC-LMSPEC-B-05: Modal tuple and array types with element modes derived from the container
// Intent: Pin that (Int64, String) @ local! and Array<String> @ local! are legal types whose elements carry the container's mode (usable as local! arguments), and that a ~local array aliased into a local? slot yields local?-mode elements; rejection of any binding or the run failing to reach the printed marker turns this case red.
// Steps:
//   1. Declare: take(s: String @ local!): Int64; assertion by binding derived elements to annotated slots (the compile-checked bindings prove the mode derivation).
//   2. Trigger: t: (Int64, String) @ local! = (1, "a") with e: String @ local! = t[1]; xs: Array<String> @ local! with take(xs[0]); ys: Array<String> @ ~local aliased to zs: Array<String> @ local? with r: String @ local? = zs[0].
//   3. Assert: scan LMSPEC-B-05-PASS — e=="a", n==5 (take returns the string's size), r=="b".

func take(s: String @ local!): Int64 { s.size }

main(): Int64 {
    let t: (Int64, String) @ local! = (1, "a")
    let e: String @ local! = t[1]
    let xs: Array<String> @ local! = ["Hello"]
    let n = take(xs[0])
    let ys: Array<String> @ ~local = ["b"]
    let zs: Array<String> @ local? = ys
    let r: String @ local? = zs[0]
    println("LMSPEC-B-05-PASS ${t[0]} ${e} ${n} ${r}")
    0
}
