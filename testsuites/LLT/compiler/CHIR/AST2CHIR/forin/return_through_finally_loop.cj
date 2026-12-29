// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args

var cleaned = 0

func find(): Int64 {
    for (i in 0..3) {
        try {
            return 7
        } finally {
            for (k in 0..3) { cleaned += 1 }
            cleaned += 10
        }
    }
    return 0
}

main(): Int64 {
    if (find() != 7) { return 1 }
    if (cleaned != 13) { return 2 }
    return 0
}
