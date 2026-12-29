// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %output

interface I1 { func foo(): Int64 { 1 } }
interface I2 <: I1 { func foo(): Int64 { 2 } }
interface I3 { func foo(): Int64 { 3 } }

open class Base {}
class Derived <: Base {}
extend Base <: I1 {}
extend Base <: I2 {}

open class Explicit { public func foo(): Int64 { 4 } }
class Child <: Explicit {}
extend Explicit <: I1 {}
extend Explicit <: I3 {}

main() {
    if (Derived().foo() != 2 || Child().foo() != 4) {
        return 1
    }
    return 0
}
