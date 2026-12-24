// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %output | compare %f

open class A {
    public open mut prop i: Int64 {
        get() { 0 }
        set(v) { }
    }
}
class B <: A {
    public mut prop i: Int64 {
        get() { 1 }
    }
}
main(): Int64 {
    let a: A = B()
    println(a.i)
    0
}

// ASSERT: scan 1
