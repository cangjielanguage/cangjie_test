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
// ASSERT: scan GC1285=7

// gc-issue-1285-const-modal-ctor-eval-folds: const evaluation folds a const modal this constructor call into its member value
// const init(this @ local!) is a documented legal form; const evaluation of const v = C().x must fold
// to the member value 7 instead of crashing, matching the ~local twin behavior. Failure signal: if
// const evaluation re-enters the modal constructor without modal support, the compile crashes and
// this case turns red.
// Steps:
//   1. Declare: class C with member x = 7 and a const init(this @ local!) with an exclave body; global const v = C().x.
//   2. Trigger: run the program, which prints the folded const value.
//   3. Assert: run prints GC1285=7; mapped to the ASSERT scan line.
class C {
    let x: Int64 = 7
    const init(this @ local!) { exclave { } }
}
const v = C().x
main(): Int64 { println("GC1285=${v}"); 0 }
