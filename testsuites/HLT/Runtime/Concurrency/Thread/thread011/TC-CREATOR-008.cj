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
// TC-CREATOR-008 nested spawn (grandchild): tail frame = child thread entry lambda at its own spawn line
// with optimization off: grandchild frames = lambda.0::lambda.0@crash line and lambda.0@child spawn line; main's spawn line must not appear in the grandchild report
// with O2 optimization on: single frame = the child entry lambda at its own spawn line (main's spawn line still absent)
// ASSERT: regex An exception has occurred
// (not O2) ASSERT: regex at creator::main::lambda\.0::lambda\.0\(\)\(.*TC-CREATOR-008\.cj:26\)
// ASSERT: regex at creator::main::lambda\.0\(\)\(.*TC-CREATOR-008\.cj:25\)
// ASSERT: regex-not \.cj:24\)

package creator

main(): Int64 {
    let futB = spawn {
        let futC = spawn {
            throw Exception("t11-07")
        }
        try { futC.get() } catch (e: Exception) {}
    }
    try { futB.get() } catch (e: Exception) {}
    return 0
}
