// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %n.cj -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// ASSERT: scan result: 1, 2, 3

// Regression for cangjie_compiler#1799: a local const reads a nested tuple binding.
func nested(): (Int64, Int64, Int64) {
    const ((a, b), c) = ((1, 2), 3)
    const t: Int64 = a
    return (t, b, c)
}

main() {
    let (x, y, z) = nested()
    println("result: ${x}, ${y}, ${z}")
}
