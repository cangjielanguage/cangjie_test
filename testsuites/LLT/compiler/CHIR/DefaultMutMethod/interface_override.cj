// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt -O0 -Woff unused %f -o %output
// EXEC: %run %output
// EXEC: %compiler %cmp_opt -O2 -Woff unused %f -o %output
// EXEC: %run %output

interface I { mut func inc(): Int64 { 1 } }
interface J <: I { mut func inc(): Int64 { 2 } }
interface K <: I {
    mut func other(): Int64 { 3 }
    mut func inc(): Int64 { 4 }
}
struct S <: J {}
struct E {}
extend E <: K {}
interface GI<T> { mut func get(value: T): T { value } }
interface GJ<T> <: GI<T> { mut func get(value: T): T { value } }
struct GS<T> <: GJ<T> {}
main(): Int64 {
    var s = S()
    var e = E()
    var g = GS<Int64>()
    if (s.inc() != 2) { return 1 }
    if (e.inc() != 4 || e.other() != 3) { return 2 }
    if (g.get(42) != 42) { return 3 }
    return 0
}
