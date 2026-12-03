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
// TC-CREATOR-007 single-frame boundary when spawn is wrapped by a helper function
// with optimization off: tail frame = submit@its spawn line; the business closure line appears only in the first frame
// with O2 optimization on: submit inlines into main, collapsed frame = main@call line
// ASSERT: regex An exception has occurred
// (not O2) ASSERT: regex at creator::biz\(\)\(.*TC-CREATOR-007\.cj:31\)
// (not O2) ASSERT: regex at creator::submit::lambda\.0\(\)\(.*TC-CREATOR-007\.cj:26\)
// (not O2) ASSERT: regex at creator::submit\(\(\) -> Unit\)\(.*TC-CREATOR-007\.cj:25\)
// (O2) ASSERT: regex at creator::main\(\)\(.*TC-CREATOR-007\.cj:35\)

package creator

func submit(body: () -> Unit): Future<Unit> {
    return spawn {
        body()
    }
}

func biz(): Unit {
    throw Exception("t11-06")
}

main(): Int64 {
    let f = submit(biz)
    try { f.get() } catch (e: Exception) {}
    return 0
}
