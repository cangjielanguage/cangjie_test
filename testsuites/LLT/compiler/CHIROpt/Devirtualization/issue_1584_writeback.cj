/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// Mut receiver boxing must preserve the original storage on both call exits.
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// EXEC: %run %output | compare %f
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// EXEC: %run %output | compare %f
// ASSERT: scan-full normal=3 thrown=3 caught=4 default=3 boxed=2 original=1 class=5 struct=7\n

class MutationException <: Exception {}

class Cell {
    let value: Int64
    init(value: Int64) { this.value = value }
}

interface I {
    mut func bump(fail: Bool): Int64
    func current(): Int64

    mut func twice(fail: Bool): Int64 {
        bump(false)
        bump(fail)
    }
}

struct S <: I {
    var n: Int64 = 1
    var cell: Cell = Cell(1)

    public mut func bump(fail: Bool): Int64 {
        n++
        cell = Cell(n)
        if (fail) { throw MutationException() }
        n
    }

    public func current(): Int64 { n }
}

class C <: I {
    var n: Int64 = 1
    public func bump(fail: Bool): Int64 {
        n++
        if (fail) { throw MutationException() }
        n
    }
    public func current(): Int64 { n }
}

interface Runner {
    mut func run(fail: Bool): Int64
    mut func runCaught(): Int64
    mut func runDefault(fail: Bool): Int64
}

class Holder<T> <: Runner where T <: I {
    var x: T
    init(x: T) { this.x = x }

    public func run(fail: Bool): Int64 {
        x.bump(false)
        x.bump(fail)
    }

    public func runDefault(fail: Bool): Int64 {
        x.twice(fail)
    }

    public func runCaught(): Int64 {
        try {
            x.bump(true)
        } catch (_: MutationException) {
            x.bump(false)
        } finally {
            x.bump(false)
        }
        x.current()
    }
}

func check(ok: Bool, name: String): Unit {
    if (!ok) { throw Exception(name) }
}

interface StructRunner {
    mut func run(fail: Bool): Int64
}

struct StructHolder<T> <: StructRunner where T <: I {
    var x: T
    init(x: T) { this.x = x }
    public mut func run(fail: Bool): Int64 {
        x.bump(false)
        x.bump(fail)
    }
}

main(): Int64 {
    let normal = Holder(S())
    var normalRunner: Runner = normal
    let result = normalRunner.run(false)
    check(result == 3 && normal.x.n == 3 && normal.x.cell.value == 3, "normal writeback")

    let thrown = Holder(S())
    var thrownRunner: Runner = thrown
    var observedException = false
    try {
        thrownRunner.run(true)
    } catch (_: MutationException) {
        observedException = true
    }
    check(observedException && thrown.x.n == 3 && thrown.x.cell.value == 3, "exception writeback")

    let caught = Holder(S())
    var caughtRunner: Runner = caught
    let caughtResult = caughtRunner.runCaught()
    check(caughtResult == 4 && caught.x.n == 4 && caught.x.cell.value == 4, "catch/finally writeback")

    var direct = S()
    try { direct.twice(true) } catch (_: MutationException) {}
    check(direct.n == 3 && direct.cell.value == 3, "default method writeback")

    // Both the default-mut wrapper and its generic field caller must copy back.
    let defaultField = Holder(S())
    var defaultRunner: Runner = defaultField
    check(defaultRunner.runDefault(false) == 3 && defaultField.x.n == 3 &&
        defaultField.x.cell.value == 3, "generic default method writeback")
    observedException = false
    try {
        defaultRunner.runDefault(true)
    } catch (_: MutationException) {
        observedException = true
    }
    check(observedException && defaultField.x.n == 5 && defaultField.x.cell.value == 5,
        "generic default method exception writeback")

    // An explicit interface conversion makes an independent value copy.
    var original = S()
    var boxed: I = original
    boxed.bump(false)
    check(boxed.current() == 2 && original.n == 1 && original.cell.value == 1, "explicit boxing")

    let object = C()
    let reference = Holder(object)
    var referenceRunner: Runner = reference
    check(referenceRunner.run(false) == 3, "reference receiver")
    try { referenceRunner.run(true) } catch (_: MutationException) {}
    check(object.n == 5 && reference.x.n == 5, "reference receiver exception")

    var structRunner: StructRunner = StructHolder(S())
    check(structRunner.run(false) == 3, "struct holder normal")
    observedException = false
    try { structRunner.run(true) } catch (_: MutationException) { observedException = true }
    let structResult = structRunner.run(false)
    check(observedException && structResult == 7, "struct holder exception writeback")

    println("normal=${result} thrown=${thrown.x.n} caught=${caughtResult} default=${direct.n} boxed=${boxed.current()} original=${original.n} class=${object.n} struct=${structResult}")
    return 0
}
