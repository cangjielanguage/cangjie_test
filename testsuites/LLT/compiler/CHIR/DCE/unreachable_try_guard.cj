// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC-PIPE-0: %compiler %cmp_opt -O0 %f -o %output 2>&1 | compare %f
// ASSERT: scan-1 warning: unreachable pattern
// EXEC-0: %run %run_opt %output %run_args
// EXEC-PIPE-0: %compiler %cmp_opt -O2 %f -o %output 2>&1 | compare %f
// ASSERT: scan-1 warning: unreachable pattern
// EXEC-0: %run %run_opt %output %run_args

func guard(): Bool {
    throw Exception("unreachable guard")
}

func select(b: Bool): Int64 {
    try {
        match (b) {
            case true => 1
            case false => 2
            case _ where guard() => 3
        }
    } catch (_: Exception) {
        4
    }
}

main(): Int64 {
    if (select(true) != 1 || select(false) != 2) {
        return 1
    }
    return 0
}
