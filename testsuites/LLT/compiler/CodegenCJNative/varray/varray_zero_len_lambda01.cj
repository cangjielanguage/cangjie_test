// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE: %compiler %cmp_opt -o %output %f
// RUN-EXEC-PIPE: %run %run_opt %output %run_args

// EXEC-PIPE: %compiler %cmp_opt -O1 -o %output %f
// RUN-EXEC-PIPE: %run %run_opt %output %run_args

// EXEC-PIPE: %compiler %cmp_opt %enableO2 -o %output %f
// RUN-EXEC-PIPE: %run %run_opt %output %run_args

// EXEC-PIPE: %compiler %cmp_opt -Os -o %output %f
// RUN-EXEC-PIPE: %run %run_opt %output %run_args

// EXEC-PIPE: %compiler %cmp_opt -Oz -o %output %f
// RUN-EXEC-PIPE: %run %run_opt %output %run_args

// The callback of a zero-length VArray must never run, at any level. The one
// extra iteration of the init loop used to call it with i == 0 at -O0, -O2, -Os
// and -Oz; at -O1 the same iteration stored into a merged stack object and broke
// llc with "CJStackPointerInserter-Check: The Imm exceeds the struct range".
// Both the callback counters and the sizes are checked below.
var int64Calls = 0
var structCalls = 0

struct Pair {
    Pair(let a: Int64, let b: Int64) {}
}

main(args: Array<String>): Int64 {
    let runtimeLen = args.size + 7
    let emptyInt64 = VArray<Int64, $0>({i =>
        int64Calls++
        i + runtimeLen
    })
    let emptyStruct = VArray<Pair, $0>({i =>
        structCalls++
        Pair(i, runtimeLen)
    })
    println("int64Calls=${int64Calls} structCalls=${structCalls} sizes=${emptyInt64.size},${emptyStruct.size}")
    if (int64Calls != 0 || structCalls != 0) {
        return 1
    }
    if (emptyInt64.size != 0 || emptyStruct.size != 0) {
        return 2
    }
    return 0
}
