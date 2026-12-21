// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %output | compare %f

interface I {
    mut func inc(d: Int64): Unit
    mut prop b: Int64 {
        get() { 1 }
        set(v) { inc(v) }
    }
}
struct S <: I {
    public var x: Int64 = 0
    public mut func inc(d: Int64): Unit { x += d }
}
main() {
    var s = S()
    s.b = 5
    println(s.x)
}

// ASSERT: scan 5
