// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt -Woff unused %n.cj -o %output
// EXEC-PIPE-0: %run %output
// EXEC: %compiler %cmp_opt -Woff unused %enableO2 %n.cj -o %output
// EXEC-PIPE-0: %run %output

interface I {
    mut func addOne(): Unit
    mut operator func +(right: Int64): Int64 {
        addOne()
        return right
    }
}
struct S <: I {
    var value: Int64
    init(value: Int64) { this.value = value }
    public mut func addOne(): Unit { value += 1 }
}
struct G<T> <: I {
    var value = 0
    let tag: T
    init(tag: T) { this.tag = tag }
    public mut func addOne(): Unit { value += 1 }
}
main(): Int64 {
    var s = S(0)
    if ((s + 5) != 5 || s.value != 1) { return 1 }
    try {
        if ((s + 6) != 6 || s.value != 2) { return 2 }
    } catch (_: Exception) { return 3 }
    var g = G<String>("tag")
    if ((g + 7) != 7 || g.value != 1 || g.tag != "tag") { return 4 }
    return 0
}
