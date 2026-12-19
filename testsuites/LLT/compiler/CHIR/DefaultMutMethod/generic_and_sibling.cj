// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt -Woff unused %n.cj -o %output
// EXEC-PIPE-0: %run %output
// EXEC: %compiler %cmp_opt -Woff unused %enableO2 %n.cj -o %output
// EXEC-PIPE-0: %run %output

interface I<T> {
    mut func set0(): Unit
    mut func bump(): Unit { set0() }
}
struct S<T> <: I<T> {
    var x: Int64
    let tag: T
    init(x: Int64, tag: T) { this.x = x; this.tag = tag }
    public mut func set0(): Unit { x = 42 }
}
func update<T>(original: S<T>): S<T> {
    var value = original
    value.bump()
    return value
}
interface Z<T> {
    func get(): T
    mut func g(): T { get() }
}
interface B<T> { mut func g(): T }
struct C <: B<Int64> & Z<Int64> {
    public func get(): Int64 { 7 }
}
interface K<T> <: Z<T> {}
struct D<T> <: K<T> {
    let value: T
    init(value: T) { this.value = value }
    public func get(): T { value }
}
main(): Int64 {
    let a = update(S<Int64>(1, 9))
    let b = update(S<String>(2, "tag"))
    var c = C()
    var d = D<String>("deep")
    if (a.x != 42 || a.tag != 9 || b.x != 42 || b.tag != "tag") { return 1 }
    if (c.g() != 7 || d.g() != "deep") { return 2 }
    return 0
}
