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
// TC-CREATOR-039 exception swallowed in-body: no-report negative
// the thread handles its own exception and exits normally: no exception report, no frame output, no creator frame leak
// ASSERT: scan handled: t11-39
// ASSERT: scan-not An exception has occurred
// ASSERT: regex-not at creator::
// ASSERT: scan-not t11-39-inner

package creator

main(): Int64 {
    let fut = spawn {
        try {
            throw Exception("t11-39-inner")
        } catch (e: Exception) {
            println("handled: t11-39")
        }
    }
    fut.get()
    return 0
}
