/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// Regression for cangjie_compiler #1590: 显式调用类型被调用方 This 覆盖.
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// EXEC: %run %output | compare %f
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// EXEC: %run %output | compare %f
// ASSERT: scan-full main: Derived\ncaller: Derived\n

open class Base {
    public static func tag(): String { "Base" }
    public static func foo(): String { tag() }
    public func caller(): String { Derived.foo() }
}
class Derived <: Base {
    public static func tag(): String { "Derived" }
}
main() {
    println("main: " + Derived.foo())
    println("caller: " + Base().caller())
}
