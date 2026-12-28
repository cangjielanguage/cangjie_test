// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan error: recursive constructor calling detected
// ASSERT: scan note: depends on

class C {
    let a = make(x: 1)
    let b = make()
    init() {}
}
func read(x!: Int64 = C().a): Int64 { x }
func make(x!: Int64 = read()): Int64 { x }
main() {}
