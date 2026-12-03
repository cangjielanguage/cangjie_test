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
// ASSERT: scan GC1325 r=42
// ASSERT: scan GC1325-GOOD

// gc-issue-1325-demode-wrap-churn-stable: a demode struct member wrapping a class survives churn
// A demode struct member of a local! class holding a class cell must stay readable (42) after a GC
// churn loop with no further writes. Failure signal: if the demode member reference registration
// drops again, the readback prints a corrupted value and BAD and this case turns red.
// Steps:
//   1. Declare: Crate with demode var w: Wrap (Wrap over Cell) built from Wrap(Cell(42)) at local!.
//   2. Trigger: run the program; it reads w.cell.v after a 2000000-iteration churn loop.
//   3. Assert: run prints GC1325 r=42 and GC1325-GOOD; mapped to the ASSERT scan lines.
class Cell {
    var v: Int64
    init(this @ ~local, x: Int64) { v = x }
}

struct Wrap {
    let cell: Cell
    init(c: Cell) { this.cell = c }
}

class Crate {
    demode var w: Wrap
    init(this @ ~local, pw: Wrap) { w = pw }
    init(this @ local!, pw: Wrap) { exclave { w = pw } }
    func read(this @ local?): Int64 { w.cell.v }
}

main(): Int64 {
    let w0 = Wrap(Cell(42))
    let b = Crate(w0) @ local!
    var acc: Int64 = 0
    var i: Int64 = 0
    while (i < 2000000) {
        let g = Cell(9)
        acc += g.v
        i += 1
    }
    let r = b.read()
    println("GC1325 r=${r}")
    if (r == 42) {
        println("GC1325-GOOD")
    } else {
        println("GC1325-BAD")
    }
    0
}
