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
// TC-CREATOR-036 multi-line body with a direct throw: deep inside the body, no function call
// with optimization off: entry lambda frame@the actual throw line (several lines below spawn, no helper), creator frame@spawn line
// with O2 optimization on: single collapsed frame = main@spawn line
// ASSERT: regex An exception has occurred
// (not O2) ASSERT: regex at creator::main::lambda\.0\(\)\(.*TC-CREATOR-036\.cj:29\)
// ASSERT: regex at creator::main\(\)\(.*TC-CREATOR-036\.cj:24\)
// ASSERT: scan-1 at creator::main()

package creator

main(): Int64 {
    let fut = spawn {
        let a = 10
        let b = a * 2
        let c = b + 3
        if (c > 20) {
            throw Exception("t11-36 c=${c}")
        }
    }
    try { fut.get() } catch (e: Exception) {}
    return 0
}
