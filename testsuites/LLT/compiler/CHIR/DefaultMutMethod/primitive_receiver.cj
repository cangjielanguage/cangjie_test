// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt -O0 %f -o %output
// EXEC: %run %output | compare %f
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// EXEC: %run %output | compare %f
// EXEC: %compiler %cmp_opt -O0 -g %f -o %output
// EXEC: %run %output | compare %f
// EXEC: %compiler %cmp_opt -O2 -g %f -o %output
// EXEC: %run %output | compare %f
// ASSERT: scan-full bumped!\n

interface I {
    mut func bump(): Unit { println("bumped!") }
}

extend Int64 <: I {}

main() {
    let i: Int64 = 10
    i.bump()
}
