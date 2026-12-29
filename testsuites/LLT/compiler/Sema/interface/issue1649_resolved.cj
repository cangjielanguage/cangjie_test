// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args

interface First {
    func foo(): Int64 { 1 }
    prop value: Int64 { get() { 10 } }
}
interface Second {
    func foo(): Int64 { 2 }
    prop value: Int64 { get() { 20 } }
}
interface Required {
    func foo(): Int64
    prop value: Int64
}

class Single <: First & Required {}
class Own <: First & Second & Required {
    public func foo(): Int64 { 3 }
    public prop value: Int64 { get() { 30 } }
}
open class Base {
    public func foo(): Int64 { 4 }
    public prop value: Int64 { get() { 40 } }
}
class Derived <: Base & First & Second & Required {}

interface Resolved <: First & Second & Required {
    func foo(): Int64 { 5 }
    prop value: Int64 { get() { 50 } }
}
class ViaInterface <: Resolved {}

func read(x: Required): Int64 { x.foo() + x.value }
main(): Int64 {
    if (read(Single()) != 11 || read(Own()) != 33) { return 1 }
    if (read(Derived()) != 44 || read(ViaInterface()) != 55) { return 2 }
    0
}
