// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// EXEC: %compiler %cmp_opt %f %enableO2 -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// ASSERT: scan nested tuple: true
// ASSERT: scan scalar element: false
// ASSERT: scan class value: false

class Item {}

func isNestedTuple<T>(value: T): Bool {
    value is (Int64, (Int64, Int64))
}

main(): Unit {
    println("nested tuple: ${isNestedTuple((1, (2, 3)))}")
    println("scalar element: ${isNestedTuple((1, 2))}")
    println("class value: ${isNestedTuple(Item())}")
}
