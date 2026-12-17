// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE: %compiler -O0 --diagnostic-format=noColor %f -o %output 2>&1 | compare %f
// EXEC-PIPE: %compiler -O2 --diagnostic-format=noColor %f -o %output 2>&1 | compare %f
// EXEC-PIPE: %compiler -O2 -g --diagnostic-format=noColor %f -o %output 2>&1 | compare %f
// EXEC: %run %run_opt %output %run_args

func idGen<T>(x: T): T { x }
func unused(y: Int64): Int64 { 0 }

main(): Int64 {
    let r = try {
        let _: Nothing = idGen<Nothing>(throw Exception("n"))
        0
    } catch (_: Exception) {
        99
    }
    println(r + unused(1))
    0
}

// ASSERT: scan-not unused variable:'x'
// ASSERT: regex unused variable:'y'
