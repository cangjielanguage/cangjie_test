// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt -O2 %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args

var empty: Array<Nothing> = []

main(): Int64 {
    var count = 0
    for (element in [1, 2, 3]) {
        count++
        empty = [break, continue]
    }
    if (count != 1 || empty.size != 0) {
        return 1
    }
    return 0
}
