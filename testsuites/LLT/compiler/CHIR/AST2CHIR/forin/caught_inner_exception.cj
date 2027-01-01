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

class Box {
    let value: Int64
    init(value: Int64) { this.value = value }
}

func fail(): Unit {
    throw Exception("inner loop")
}

func countCaught(): Int64 {
    var caught = 0
    for (i in 0..3) {
        try {
            for (j in 0..2) {
                fail()
            }
        } catch (_: Exception) {
            caught += 1
        }
    }
    return caught
}

func afterNestedLoops(): Box {
    for (i in 0..2) {
        try {
            for (j in 0..2) {
                for (k in 0..2) {
                    fail()
                }
            }
        } catch (_: Exception) {}
    }
    return Box(42)
}

main(): Int64 {
    // Handling the inner exception must allow the outer loop to finish normally.
    if (countCaught() != 3) { return 1 }
    if (afterNestedLoops().value != 42) { return 2 }
    return 0
}
