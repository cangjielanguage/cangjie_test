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
// ASSERT: scan LMSPEC-B-06-PASS

// TC-LMSPEC-B-06: Tuple literal mode is the least upper bound of its arguments' modes
// Intent: Pin that a tuple of two ~local arguments infers ~local and a tuple mixing local! and ~local infers local?, with the whole tuple binding to the matching modal slot and elements reading at the derived mode; rejection of either face or the run failing to reach the printed marker turns this case red.
// Steps:
//   1. Declare: x: String @ local!, y: String @ ~local; assertion by binding the inferred tuples to annotated slots (the compile-checked bindings prove the inference).
//   2. Trigger: a2 = ("Bye", y) binding to (String, String) @ ~local, a3 = (x, y) binding to (String, String) @ local?, e2: String @ ~local = a2[0], e3: String @ local? = a3[0].
//   3. Assert: scan LMSPEC-B-06-PASS — q2[0]=="Bye", q3[0]=="A", e2=="Bye", e3=="A".

main(): Int64 {
    let x: String @ local! = "A"
    let y: String @ ~local = "B"
    let a2 = ("Bye", y)
    let a3 = (x, y)
    let q2: (String, String) @ ~local = a2
    let q3: (String, String) @ local? = a3
    let e2: String @ ~local = a2[0]
    let e3: String @ local? = a3[0]
    println("LMSPEC-B-06-PASS ${q2[0]}${q3[0]}${e2}${e3}")
    0
}
