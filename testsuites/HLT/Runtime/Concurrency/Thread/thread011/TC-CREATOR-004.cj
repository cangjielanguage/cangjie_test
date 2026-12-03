/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE-1: %run %run_opt %output %run_args 2>&1 | compare %f
//
// TC-CREATOR-004 uncaught exception on the main thread has no creator frame (frame appears exactly once, never duplicated)
// rc=1; scan-1 pins the main frame count (the count assert applies where the process runs on the host: device-channel runners re-print reports when the exit is non-zero)
// ASSERT: regex An exception has occurred
// ASSERT: regex at creator::main\(\)\(.*TC-CREATOR-004\.cj:22\)
// (native_compilation) ASSERT: scan-1 at creator::main()

package creator

main(): Int64 {
    throw Exception("t11-04")
}
