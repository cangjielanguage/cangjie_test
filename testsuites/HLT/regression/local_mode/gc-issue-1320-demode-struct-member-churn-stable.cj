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
// ASSERT: scan GC1320 rF=42, rDC=42
// ASSERT: scan GC1320-GOOD

// gc-issue-1320-demode-struct-member-churn-stable: class members inside demode struct members survive churn
// Writing the class members of a demode struct member (both the struct itself and its nested class
// member) on a local! holder must keep them readable (42/42) after a GC churn loop. Failure signal:
// if the demode struct nested reference registration drops again, the readback prints corrupted
// values and BAD and this case turns red.
// Steps:
//   1. Declare: Holder with demode var d: W and demode var f: Cell, both rewritten through local! methods.
//   2. Trigger: run the program; it reads f.y and d.c.y after a 2000000-iteration churn loop.
//   3. Assert: run prints GC1320 rF=42, rDC=42 and GC1320-GOOD; mapped to the ASSERT scan lines.
class Cell {
    var y: Int64
    init(this @ ~local) { y = 42 }
}

struct W {
    var c: Cell
    init(this @ ~local) { c = Cell() }
}

class Junk {
    var t: Int64
    init(this @ ~local, i: Int64) { t = 1000000 + i }
}

class Holder {
    demode var d: W
    demode var f: Cell
    init(this @ local!) { exclave { d = W(); f = Cell() } }
    func setF(this @ local!): Unit { f = Cell() }
    func setDC(this @ local!): Unit { d.c = Cell() }
    func readF(this @ local?): Int64 { f.y }
    func readDC(this @ local?): Int64 { d.c.y }
}

main(): Int64 {
    let a: Holder @local! = Holder() @local!
    a.setF()
    a.setDC()
    var acc: Int64 = 0
    var i: Int64 = 0
    while (i < 2000000) {
        let j = Junk(i)
        acc += j.t % 7
        i += 1
    }
    let rF = a.readF()
    let rDC = a.readDC()
    println("GC1320 rF=${rF}, rDC=${rDC}")
    if (rF != 42 || rDC != 42) {
        println("GC1320-BAD")
    } else {
        println("GC1320-GOOD")
    }
    0
}
