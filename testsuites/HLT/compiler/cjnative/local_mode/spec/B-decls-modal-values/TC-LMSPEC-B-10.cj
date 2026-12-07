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
// ASSERT: scan LMSPEC-B-10-PASS

// TC-LMSPEC-B-10: Top-level variables typed ~local, with function-call initializers
// Intent: Pin that a top-level var and let may be typed T @ ~local with arbitrary initializer expressions including function calls, and main may read and write them; rejection of the declarations or the read-write or the run failing to reach the printed marker turns this case red.
// Steps:
//   1. Declare: var G: Int64 @ ~local = 10 and let K: Int64 @ ~local = helper(); assertion by reading back after mutation.
//   2. Trigger: G = G + 1 in main.
//   3. Assert: scan LMSPEC-B-10-PASS — G==11 and K==20.

var G: Int64 @ ~local = 10
let K: Int64 @ ~local = helper()

func helper(): Int64 {
    20
}

main(): Int64 {
    G = G + 1
    println("LMSPEC-B-10-PASS ${G} ${K}")
    0
}
