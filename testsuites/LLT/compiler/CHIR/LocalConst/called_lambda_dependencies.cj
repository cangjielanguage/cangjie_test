// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args
// EXEC: %compiler %cmp_opt -O1 %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args
// EXEC: %compiler %cmp_opt -Os %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args
// EXEC: %compiler %cmp_opt -Oz %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args

struct Offset {
    const Offset(let value: Int64) {}
}

func throughAlias(): Int64 {
    const offset = Offset(41)
    const read = { => offset.value }
    const alias = read
    const result = alias()
    return result
}

main(): Int64 {
    const add = { x: Int64 => x + 7 }
    const forward = { x: Int64 => add(x) }
    const result = forward(1)
    if (result != 8) { return 1 }
    if (throughAlias() != 41) { return 2 }
    return 0
}
