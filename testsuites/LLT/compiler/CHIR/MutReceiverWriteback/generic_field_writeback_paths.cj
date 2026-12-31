// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// Issue #2149: preserve mutations, results and exceptions through generic fields.
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// EXEC: %run %output | compare %f
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// EXEC: %run %output | compare %f
// EXEC: %compiler %cmp_opt -O0 -g %f -o %output
// EXEC: %run %output | compare %f
// EXEC: %compiler %cmp_opt -O2 -g %f -o %output
// EXEC: %run %output | compare %f
// ASSERT: scan-full normal=2 caught=5 default=2 nested=1 class=1 boxed=1 original=0\n

class MutationException <: Exception {}
let failure = MutationException()

class Cell {
    let value: Int64
    init(value: Int64) { this.value = value }
}

interface Counter {
    mut func bump(fail: Bool): Int64
    func current(): Int64
    mut func twice(): Int64 {
        bump(false)
        bump(true)
    }
}

struct ValueCounter <: Counter {
    var n: Int64 = 0
    var cell: Cell = Cell(0)
    public mut func bump(fail: Bool): Int64 {
        n++
        cell = Cell(n)
        if (fail) { throw failure }
        n
    }
    public func current(): Int64 { n }
}

class RefCounter <: Counter {
    var n: Int64 = 0
    public func bump(fail: Bool): Int64 {
        n++
        if (fail) { throw failure }
        n
    }
    public func current(): Int64 { n }
}

class Holder<T> where T <: Counter {
    var value: T
    init(value: T) { this.value = value }
    func run(fail: Bool): Int64 {
        value.bump(false)
        value.bump(fail)
    }
    func runCaught(): Int64 {
        try {
            value.bump(true)
        } catch (e: MutationException) {
            if (!refEq(e, failure)) { throw Exception("changed exception") }
            value.bump(false)
        } finally {
            value.bump(false)
        }
        value.current()
    }
    func runDefault(): Int64 { value.twice() }
}

struct Pair<T> {
    var value: T
    init(value: T) { this.value = value }
}

class Nested<T> where T <: Counter {
    var pair: Pair<T>
    init(value: T) { pair = Pair(value) }
    func run(): Int64 { pair.value.bump(true) }
}

func check(ok: Bool): Unit {
    if (!ok) { throw Exception("writeback lost") }
}

main(): Int64 {
    let normal = Holder(ValueCounter())
    check(normal.run(false) == 2 && normal.value.n == 2 && normal.value.cell.value == 2)
    let caught = Holder(ValueCounter())
    try { caught.run(true) } catch (e: MutationException) { check(refEq(e, failure)) }
    check(caught.value.n == 2 && caught.value.cell.value == 2)
    check(caught.runCaught() == 5 && caught.value.cell.value == 5)
    let defaultField = Holder(ValueCounter())
    try { defaultField.runDefault() } catch (e: MutationException) { check(refEq(e, failure)) }
    check(defaultField.value.n == 2 && defaultField.value.cell.value == 2)
    let nested = Nested(ValueCounter())
    try { nested.run() } catch (e: MutationException) { check(refEq(e, failure)) }
    check(nested.pair.value.n == 1 && nested.pair.value.cell.value == 1)
    let object = RefCounter()
    let reference = Nested(object)
    try { reference.run() } catch (e: MutationException) { check(refEq(e, failure)) }
    check(object.n == 1 && reference.pair.value.n == 1)

    var original = ValueCounter()
    var boxed: Counter = original
    try { boxed.bump(true) } catch (e: MutationException) { check(refEq(e, failure)) }
    check(boxed.current() == 1 && original.n == 0 && original.cell.value == 0)
    println("normal=${normal.value.n} caught=${caught.value.n} default=${defaultField.value.n} nested=${nested.pair.value.n} class=${object.n} boxed=${boxed.current()} original=${original.n}")
    return 0
}
