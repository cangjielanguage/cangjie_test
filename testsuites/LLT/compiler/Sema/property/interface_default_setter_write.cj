// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %output | compare %f

interface I {
    mut prop a: Int64
    mut prop b: Int64 {
        get() { a * 2 }
        set(v) { a = v + 1 }
    }
}
struct S1 <: I {
    public var _a: Int64 = 3
    public mut prop a: Int64 {
        get() { _a }
        set(v) { _a = v }
    }
}
struct S2 {
    public var _a: Int64 = 3
}
extend S2 <: I {
    public mut prop a: Int64 {
        get() { _a }
        set(v) { _a = v }
    }
}
func genMut<T>(x: T): Int64 where T <: I {
    var y = x
    y.b = 10
    return y.a
}
main() {
    var s1 = S1()
    s1.b = 10
    var s2 = S2()
    s2.b = 10
    println("s1=${s1.a}|s2=${s2.a}|gen1=${genMut(S1())}|gen2=${genMut(S2())}")
}

// ASSERT: scan s1=11|s2=11|gen1=11|gen2=11
