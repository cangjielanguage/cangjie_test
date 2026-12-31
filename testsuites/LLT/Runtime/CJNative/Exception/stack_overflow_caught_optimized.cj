// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt -O0 %f -o %output.O0
// RUN-EXEC-PIPE-1: %run %run_opt %output.O0 %run_args 2>&1 | compare %f
// EXEC: %compiler %cmp_opt -O1 %f -o %output.O1
// RUN-EXEC-PIPE-1: %run %run_opt %output.O1 %run_args 2>&1 | compare %f
// EXEC: %compiler %cmp_opt -O2 %f -o %output.O2
// RUN-EXEC-PIPE-1: %run %run_opt %output.O2 %run_args 2>&1 | compare %f
// ASSERT: scan caught

// Keep the SDK stack-map mode and trigger a real overflow on this thread's
// initial stack, without growing it to 1 GB before reaching the exception path.
foreign {
    func CJ_CJThreadSetStackGrow(enabled: Bool): Int32
}

func r(n: Int64): Int64 {
    return 1 + r(n + 1)
}

main(): Int64 {
    if (unsafe { CJ_CJThreadSetStackGrow(false) } != 0) {
        throw Exception("Failed to disable stack growth")
    }
    try {
        return r(0)
    } catch (e: StackOverflowError) {
        println("caught")
        return 1
    } finally {
        unsafe { CJ_CJThreadSetStackGrow(true) }
    }
}
