// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %output | compare %f
// ASSERT: scan 42
// ASSERT: scan 2

class C {
    let value: Int64
    init(x!: Int64 = make()) { value = x }
}
func make(): Int64 { C(x: 42).value }
class Explicit {
    let a = helper(x: 1)
    let b = helper(x: 2)
    init() {}
}
func helper(x!: Int64 = Explicit().a): Int64 { x }

main() {
    println(C().value)
    println(Explicit().b)
}
