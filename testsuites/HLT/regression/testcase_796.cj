/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// Regression for https://gitcode.com/Cangjie/cangjie_compiler/issues/1350
// Default value of a non-Copyable @local! named parameter of a nested
// function used to be memory-trampled by subsequent @local! allocations in
// the callee body; calling the nested function with the default argument
// must still observe the correct Box(9) field values (sum = 36).
// EXEC: %compiler %local %cmp_opt --experimental --enable-local-mode %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: scan 36

class Box {
    public var v: Int64 = 0
    public var f1: Int64 = 1
    public var f2: Int64 = 2
    public var f3: Int64 = 3
    public init(t: Int64) { v = t; f1 = t; f2 = t; f3 = t }
    public init(this @ local!, t: Int64) { exclave { v = t; f1 = t; f2 = t; f3 = t } }
}

func outer(): Int64 {
    func inner(a!: Box @local! = Box(9) @local!): Int64 {
        let junk1 = Box(111) @local!
        let junk2 = Box(222) @local!
        let junk3 = Box(333) @local!
        let junk4 = Box(444) @local!
        return a.v + a.f1 + a.f2 + a.f3
    }
    return inner()
}

main(): Int64 {
    println(outer())
    0
}
