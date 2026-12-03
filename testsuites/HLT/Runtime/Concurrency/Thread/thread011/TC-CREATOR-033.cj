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
// TC-CREATOR-033 global variable initialized directly by spawn
// attribution and line correct; the creator frame has the no-signature shape at creator::gf (global-initializer synthetic context)
// the gf frame has the same shape with optimization off and with O2 optimization on (the initializer context is not rewritten by inlining)
// ASSERT: regex An exception has occurred
// (not O2) ASSERT: regex at creator::gf::lambda\.0\(\)\(.*TC-CREATOR-033\.cj:23\)
// ASSERT: regex at creator::gf\(.*TC-CREATOR-033\.cj:22\)

package creator

let gf: Future<Unit> = spawn {
    throw Exception("t11-24g")
}

main(): Int64 {
    try { gf.get() } catch (e: Exception) {}
    return 0
}
