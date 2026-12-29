// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler %cmp_opt %local -O0 %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args
// EXEC: %compiler %cmp_opt %local -O2 %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args

var cleaned = 0

func find(x: Int64): ?Int64 @local! {
    for (i in 0..3) {
        try {
            return x
        } finally {
            for (k in 0..3) { cleaned += 1 }
            cleaned += 10
        }
    }
    return 0
}

main(): Int64 {
    let result = find(7)
    if (result.getOrThrow() != 7) { return 1 }
    if (cleaned != 13) { return 2 }
    return 0
}
