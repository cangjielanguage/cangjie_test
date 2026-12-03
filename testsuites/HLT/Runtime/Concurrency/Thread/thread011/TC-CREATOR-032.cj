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
// TC-CREATOR-032 spawn during global variable initialization (IIFE initializer)
// with optimization off: creator frame = creator::gv::lambda.0()@spawn line; with O2 optimization on: the initializer inlines, collapsed frame = creator::gv@declaration line (no-signature shape)
// the main thread sleeps to let the report flush
// ASSERT: regex An exception has occurred
// (not O2) ASSERT: regex at creator::gv::lambda\.0::lambda\.0\(\)\(.*TC-CREATOR-032\.cj:24\)
// (not O2) ASSERT: regex at creator::gv::lambda\.0\(\)\(.*TC-CREATOR-032\.cj:23\)

package creator

let gv: Int64 = { =>
    spawn {
        throw Exception("t11-23g")
    }
    return 0
}()

main(): Int64 {
    sleep(Duration.second)
    return 0
}
