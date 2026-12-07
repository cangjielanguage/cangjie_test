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
// ASSERT: scan PASS-C15-A
// ASSERT: scan-not FAIL

// TC-LMSPEC-C-15: A default-mode finalizer on a class with only ~local constructors is accepted
// Intent: Pin that ~init() without a this specifier (equivalent to this @ ~local) satisfies the supertype rule against an all-~local constructor set and compiles, with construction and main running normally (finalizer execution itself is not observable; the case pins compile acceptance and run health); rejection turns the case red.
// Steps:
//   1. Declare: class FC with init(this @ ~local) and ~init().
//   2. Trigger: construct FC() and run main to completion.
//   3. Assert: scan PASS-C15-A; scan-not FAIL.

class FC {
    init(this @ ~local) {}
    ~init() {}
}

main(): Int64 {
    let c: FC @~local = FC()
    println("PASS-C15-A")
    return 0
}
