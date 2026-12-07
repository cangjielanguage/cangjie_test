/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE-1: %run %run_opt %output %run_args 2>&1 | compare %f
//
// TC-CREATOR-009 exception rethrown to the waiting thread via Future.get (two report segments, rc=1)
// with optimization off: both segments share the same frame sequence (lambda@crash line + main@spawn line); the rethrow line must not appear; with O2 optimization on each segment collapses to one frame = main@spawn line
// the segment-count assert applies only where the process runs on the host: device-channel runners re-print reports when the exit is non-zero
// (native_compilation) ASSERT: scan-2 An exception has occurred
// (not O2) ASSERT: regex at creator::main::lambda\.0\(\)\(.*TC-CREATOR-009\.cj:26\)
// ASSERT: regex at creator::main\(\)\(.*TC-CREATOR-009\.cj:25\)
// ASSERT: regex-not \.cj:32\)
// ASSERT: scan caught: t11-08

package creator

main(): Int64 {
    let fut = spawn {
        throw Exception("t11-08")
    }
    try {
        fut.get()
    } catch (e: Exception) {
        println("caught: t11-08")
        throw e
    }
    return 0
}
