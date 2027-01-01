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

let ((a, b), c) = ((10, 20), 12)

func fail(): Nothing {
    throw Exception("local initializer")
}

main(): Int64 {
    try {
        let (x, y): (Int64, Int64) = fail()
        println(x + y)
    } catch (_: Exception) {
        if (a + b + c == 42) { return 0 }
    }
    return 1
}
