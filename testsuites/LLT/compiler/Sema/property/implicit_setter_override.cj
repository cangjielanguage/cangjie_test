// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %output | compare %f

open class A {
    public var v = 0
    public open mut prop p: Int64 {
        get() { v }
        set(x) { v = x }
    }
}
open class B <: A {}
class C <: B {
    public mut prop p: Int64 {
        set(x) { v = x + 1 }
    }
}
main() {
    let a: A = C()
    a.p = 41
    println(a.p)
}

// ASSERT: scan 42
