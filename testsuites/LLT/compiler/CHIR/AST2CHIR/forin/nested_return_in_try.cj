// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// [Regression guard] A return that leaves nested for-in loops inside a try body
// keeps a positive delay-exit level (2 per enclosing for-in) until the loops are
// unwound, while a delayed implicit exception keeps an odd one (2 * n + 1). The
// for-in end check used to treat any positive level as a pending throw and
// rethrew the current exception; on a return path there is no exception, so the
// generated code called CJ_MCC_ThrowException with a null exception and crashed
// in the EH table scan (issue #1526). The overflow case guards the other
// direction: a real delayed exception must still be rethrown after unwinding.

// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: scan tc=42
// ASSERT: scan finally
// ASSERT: scan tf=42
// ASSERT: scan d3=42
// ASSERT: scan ov=88
// ASSERT: scan th=7

func nestedTryCatch(): Int64 {
    for (i in 0..2) {
        try {
            for (j in 0..2) {
                return 42
            }
        } catch (_: Exception) {
            return -1
        }
    }
    return 0
}

func nestedTryFinally(): Int64 {
    for (i in 0..2) {
        try {
            for (j in 0..2) {
                return 42
            }
        } finally {
            println("finally")
        }
    }
    return 0
}

func deepNestedTryCatch(): Int64 {
    try {
        for (i in 0..2) {
            for (j in 0..2) {
                for (k in 0..2) {
                    return 42
                }
            }
        }
    } catch (_: Exception) {
        return -1
    }
    return 0
}

func overflowInNestedForIn(): Int64 {
    var x = Int64.Max
    try {
        for (i in 0..2) {
            for (j in 0..2) {
                x += 1
            }
        }
    } catch (_: Exception) {
        return 88
    }
    return 0
}

func explicitThrowInNestedForIn(): Int64 {
    try {
        for (i in 0..2) {
            for (j in 0..2) {
                throw Exception("x")
            }
        }
    } catch (_: Exception) {
        return 7
    }
    return 0
}

main(): Int64 {
    println("tc=${nestedTryCatch()}")
    println("tf=${nestedTryFinally()}")
    println("d3=${deepNestedTryCatch()}")
    println("ov=${overflowInNestedForIn()}")
    println("th=${explicitThrowInNestedForIn()}")
    0
}
