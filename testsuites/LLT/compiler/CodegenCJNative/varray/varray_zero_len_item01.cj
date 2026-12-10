// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE: %compiler %cmp_opt -o %output %f
// RUN-EXEC-PIPE: %run %run_opt %output %run_args

// EXEC-PIPE: %compiler %cmp_opt %enableO2 -o %output %f
// RUN-EXEC-PIPE: %run %run_opt %output %run_args
main(args: Array<String>): Int64 {
    let runtimeLen = args.size + 7
    let empty = VArray<Int64, $0>(repeat: runtimeLen)
    println("size=${empty.size}")
    if (empty.size != 0) {
        return 1
    }
    return 0
}
