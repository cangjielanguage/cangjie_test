/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare %f
//
// TC-CREATOR-016 pcArray consumer compatibility: printStackTrace reads the stack data directly
// two same-shape segments: the thread-exit report and the printStackTrace block; with optimization off both contain the crash frame and the creator frame
// with O2 optimization on each segment collapses to the creator frame only; the creator frame lives in the exception object (pcArray +3), observable via the public API
// ASSERT: scan-2 An exception has occurred
// ASSERT: scan-2 at creator::main()
// (not O2) ASSERT: scan-2 at creator::main::lambda.0()
// ASSERT: regex at creator::main\(\)\(.*TC-CREATOR-016\.cj:27\)
// (not O2) ASSERT: regex at creator::main::lambda\.0\(\)\(.*TC-CREATOR-016\.cj:28\)
// ASSERT: scan caught: t11-40
// ASSERT: scan Exception: t11-40

package creator

main(): Int64 {
    let fut = spawn {
        throw Exception("t11-40")
    }
    try {
        fut.get()
    } catch (e: Exception) {
        println("caught: t11-40")
        e.printStackTrace()
    }
    return 0
}
