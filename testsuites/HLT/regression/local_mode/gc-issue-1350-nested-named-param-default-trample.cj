/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// ASSERT: scan GC1350_VAL=36

// gc-issue-1350-nested-named-param-default-trample: nested function named parameter default value keeps its own object intact
// Intent: The @local! default value of a nested function non-Copyable named parameter must arrive untrampled: inner reads back exactly the fields of the Box(9) instance built in its default expression while four junk Boxes are allocated in the body. A default binding that tramples or is trampled by body allocations turns this case red.
// Steps:
//   1. Declare: class Box with v/f1/f2/f3 fields and two constructors (plain and this @ local! under exclave); nested function inner with named parameter a!: Box @local! defaulting to Box(9) @local!.
//   2. Trigger: outer() calls inner() without arguments; inner allocates four junk Box instances (111/222/333/444) after the default binding, then sums a.v + a.f1 + a.f2 + a.f3.
//   3. Assert: run prints GC1350_VAL=36 (9+9+9+9); any other value means the default object was trampled.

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
    println("GC1350_VAL=${outer()}")
    0
}
