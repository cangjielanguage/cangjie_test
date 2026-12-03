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
// TC-CREATOR-027 spawn host = enum member function
// with optimization off: creator frame = creator::E::launch()@spawn line; with O2 optimization on: launch inlines into main, collapsed frame = main@call line
// ASSERT: regex An exception has occurred
// (not O2) ASSERT: regex at creator::E::launch::lambda\.0\(\)\(.*TC-CREATOR-027\.cj:26\)
// (not O2) ASSERT: regex at creator::E::launch\(\)\(.*TC-CREATOR-027\.cj:25\)
// (O2) ASSERT: regex at creator::main\(\)\(.*TC-CREATOR-027\.cj:34\)

package creator

enum E {
    A | B
    func launch(): Unit {
        let fut = spawn {
            throw Exception("t11-12")
        }
        try { fut.get() } catch (e: Exception) {}
    }
}

main(): Int64 {
    let e = E.A
    e.launch()
    return 0
}
