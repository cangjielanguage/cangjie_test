/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare %f
//
// TC-CREATOR-021 the tail frame carries no more information than ordinary frames: no raw instruction addresses or layout details
// ASSERT: regex An exception has occurred
// (not O2) ASSERT: regex at creator::main::lambda\.0\(\)\(.*TC-CREATOR-021\.cj:23\)
// ASSERT: regex at creator::main\(\)\(.*TC-CREATOR-021\.cj:22\)
// ASSERT: regex-not 0x[0-9a-fA-F]{8,}

package creator

main(): Int64 {
    let fut = spawn {
        throw Exception("t11-22")
    }
    try { fut.get() } catch (e: Exception) {}
    return 0
}
