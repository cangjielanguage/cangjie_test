// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: scan start:12 end:21

func flag(name: String): Bool {
    print(name)
    true
}

main() {
    for (i in Range<Int64>(1, 2, (1), flag("start:"), true, true)) {
        print(i)
    }
    print(" ")
    for (i in Range<Int64>(2, 1, (-1), true, flag("end:"), true)) {
        print(i)
    }
    println()
}
