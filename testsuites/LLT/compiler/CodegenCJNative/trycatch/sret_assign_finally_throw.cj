// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt -O2 %n.cj -o %n.%suffix
// EXEC: %run %run_opt %n.%suffix

struct S {
    var a: Int64 = 1
    var b: Int64 = 2
    var c: Int64 = 3
    var d: Int64 = 4
    init(a: Int64, b: Int64, c: Int64, d: Int64) {
        this.a = a
        this.b = b
        this.c = c
        this.d = d
    }
}

func makeThrow(flag: Bool): S {
    try {
        return S(999, 888, 777, 666)
    } finally {
        if (flag) {
            throw Exception("boom")
        }
    }
    return S(0, 0, 0, 0)
}

main(args: Array<String>): Int64 {
    var s = S(1, 2, 3, 4)
    try {
        s = makeThrow(true)
    } catch (_: Exception) {
    }
    // finally 抛异常，挂起的 return 作废，赋值没有发生，s 保持旧值。
    if (s.a != 1) {
        return 1
    }
    // finally 不抛异常，赋值正常生效。
    try {
        s = makeThrow(false)
    } catch (_: Exception) {
        return 2
    }
    if (s.a != 999) {
        return 3
    }
    return 0
}
