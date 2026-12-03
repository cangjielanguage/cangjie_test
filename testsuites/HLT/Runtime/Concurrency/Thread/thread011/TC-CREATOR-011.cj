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
// TC-CREATOR-011 loop spawn: threads from the same spawn statement share one tail frame
// 10 threads all crash, the creator frame text appears exactly 10 times (the creator frame text is the same with optimization off and with O2 optimization on)
// ASSERT: regex An exception has occurred
// ASSERT: scan-10 at creator::main()
// ASSERT: regex at creator::main\(\)\(.*TC-CREATOR-011\.cj:26\)

package creator

import std.collection.ArrayList

main(): Int64 {
    let fs = ArrayList<Future<Unit>>()
    for (i in 0..10) {
        let fut: Future<Unit> = spawn {
            throw Exception("t11-17 i=${i}")
        }
        fs.add(fut)
    }
    for (f in fs) {
        try { f.get() } catch (e: Exception) {}
    }
    return 0
}
