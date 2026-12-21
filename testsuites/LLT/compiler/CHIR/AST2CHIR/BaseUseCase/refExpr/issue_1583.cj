/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// Regression for cangjie_compiler #1583: 静态方法引用包装固定了错误 This.
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// EXEC: %run %output | compare %f
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// EXEC: %run %output | compare %f
// ASSERT: scan-full 2\n

open class A {
    static public func foo(): Int64 { return 1 }
    public func getRef(): () -> Int64 { return foo }
}
class B <: A {
    static public func foo(): Int64 { return 2 }
}

main() {
    let a: A = B()
    let f = a.getRef()
    println(f())
}
