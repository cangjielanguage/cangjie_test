// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime library Exception.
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

// The regression signal of the zero-length part is that it compiles: the init
// loop used to store one element into the zero-sized array, which from -O1 up
// broke llc with "CJStackPointerInserter-Check: The Imm exceeds the struct
// range" once the zero-sized array was merged into a neighbouring stack object.
// Hence the case runs at -O0, -O1, -O2, -Os and -Oz.
// The size of a VArray<Int64, $0> is a compile-time constant, so it is only
// printed here; the runtime assertion below is the positive control that the
// same loop still fills a non-empty VArray.
main(args: Array<String>): Int64 {
    let runtimeLen = args.size + 7
    let empty = VArray<Int64, $0>(repeat: runtimeLen)
    let three = VArray<Int64, $3>(repeat: runtimeLen)
    println("sizes=${empty.size} ${three.size}")
    if (three[0] != runtimeLen || three[1] != runtimeLen || three[2] != runtimeLen) {
        return 1
    }
    return 0
}
