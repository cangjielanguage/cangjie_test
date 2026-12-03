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
// TC-CREATOR-034 spawn inside static init()
// with optimization off: creator frame = creator::CStatic::static.init()@spawn line
// with O2 optimization on: collapsed frame = at creator::CStatic::$init(:line) without a file name field
// ASSERT: regex An exception has occurred
// (not O2) ASSERT: regex at creator::CStatic::static\.init::lambda\.0\(\)\(.*TC-CREATOR-034\.cj:26\)
// (not O2) ASSERT: regex at creator::CStatic::static\.init\(\)\(.*TC-CREATOR-034\.cj:25\)
// (O2) ASSERT: regex at creator::CStatic::\$init\(

package creator

class CStatic {
    static init() {
        spawn {
            throw Exception("t11-25s")
        }
    }
}

main(): Int64 {
    let _ = CStatic()
    sleep(Duration.second)
    return 0
}
