/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// Regression for cangjie_compiler #1596: 异常展开时 mut 包装漏写回.
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// EXEC: %run %output | compare %f
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// EXEC: %run %output | compare %f
// ASSERT: scan-full direct=42 iface=42\n

interface I {
    mut func setX(v: Int64): Unit
    mut func run(): Unit {
        setX(42)
        throw Exception("boom")
    }
}

struct S <: I {
    public var x: Int64 = 0
    public mut func setX(v: Int64): Unit {
        x = v
    }
}

main(): Int64 {
    var s = S()
    try { s.run() } catch (_: Exception) {}

    var i: I = S()
    try { i.run() } catch (_: Exception) {}
    let s2 = (i as S).getOrThrow()

    println("direct=${s.x} iface=${s2.x}")
    return 0
}
