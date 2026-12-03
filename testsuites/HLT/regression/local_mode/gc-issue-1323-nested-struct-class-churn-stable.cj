/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */


// LEVEL: 0
// EXEC: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// ASSERT: scan GC1323 r=42
// ASSERT: scan GC1323-GOOD

// gc-issue-1323-nested-struct-class-churn-stable: the innermost class member of a class-struct-struct chain survives churn
// Writing the innermost class cell through a chain of two nested structs held in a demode member must
// keep it readable (42) after a GC churn loop. Failure signal: if the path store drops the write
// barrier again, the readback prints a corrupted value and BAD and this case turns red.
// Steps:
//   1. Declare: Store with demode var outer: Outer (Outer over Inner over Cell) and setInnerC writing the cell.
//   2. Trigger: run the program; it reads outer.i.c.v after a 2000000-iteration churn loop.
//   3. Assert: run prints GC1323 r=42 and GC1323-GOOD; mapped to the ASSERT scan lines.
class Cell {
    var v: Int64
    init(this @ ~local, x: Int64) { v = x }
}

struct Inner {
    var c: Cell
    init(c: Cell) { this.c = c }
}

struct Outer {
    var i: Inner
    init(i: Inner) { this.i = i }
}

class Store {
    demode var outer: Outer
    init(this @ ~local, o: Outer) { outer = o }
    init(this @ local!, o: Outer) { exclave { outer = o } }
    func setInnerC(this @ local!, c: Cell): Unit { exclave { outer.i.c = c } }
    func readW(this @ local?): Int64 { outer.i.c.v }
}

main(): Int64 {
    let b = Store(Outer(Inner(Cell(1)))) @ local!
    b.setInnerC(Cell(42))
    var acc: Int64 = 0
    var i: Int64 = 0
    while (i < 2000000) {
        let g = Cell(9)
        acc += g.v
        i += 1
    }
    let r = b.readW()
    println("GC1323 r=${r}")
    if (r == 42) {
        println("GC1323-GOOD")
    } else {
        println("GC1323-BAD")
    }
    0
}
