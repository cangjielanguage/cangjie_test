// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: check_lambda_clone_metadata.py
// EXEC: %compiler %cmp_opt -O0 -Woff all %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// EXEC: %compiler %cmp_opt -O2 -Woff all %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// (DEBUG_OPTION) EXEC: %compiler %cmp_opt -O2 -Woff all --dump-chir %f -o %output
// (DEBUG_OPTION) EXEC: %python check_lambda_clone_metadata.py defaults %n
// EXEC: %compiler %cmp_opt -O2 -g -Woff all %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// (DEBUG_OPTION) EXEC: %compiler %cmp_opt -O2 -g -Woff all --dump-chir %f -o %output
// (DEBUG_OPTION) EXEC: %python check_lambda_clone_metadata.py defaults %n --keep-original
// ASSERT: scan-full 84\n164\n22\n

// With -g both the original and cloned host/default-value links must stay intact.
func run(seed: Int64): Int64 {
    return ({ =>
        func inner(value!: Int64 = seed + 1): Int64 { value * 2 }
        inner() + inner()
    })()
}
func runGeneric(seed: Int64): Int64 {
    return ({ =>
        func inner<T>(x: T, value!: Int64 = seed + 1): Int64 { value }
        inner<Int64>(1) + inner<String>("one")
    })()
}
main(): Int64 {
    println(run(20))
    println(run(40))
    println(runGeneric(10))
    return 0
}
