// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %local %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f

class Box {
    public var n: Int64
    init(n: Int64) { this.n = n }
    exclave init(this @local!, n: Int64) { this.n = n }
}

// f operands: parameter mode ~local / @local! / @local?
func plainIntToBox(x: Int64): Box { Box(x) }
exclave func intToLocalBox(x: Int64): Box @local! { Box(x) }
exclave func intToMaybeBox(x: Int64): Box @local? { Box(x) }
exclave func localBoxToLocalBox(b: Box @local!): Box @local! { Box(b.n + 1) }
exclave func maybeBoxToMaybeBox(b: Box @local?): Box @local? { Box(b.n + 1) }

// g operands: parameter mode ~local / @local! / @local?, return mode ~local / @local! / @local?
func boxToInt(b: Box): Int64 { b.n }
exclave func localBoxToInt(b: Box @local!): Int64 { b.n }
func maybeBoxToInt(b: Box @local?): Int64 { b.n }
exclave func intToLocalBox2(x: Int64): Box @local! { Box(x + 2) }
exclave func intToMaybeBox2(x: Int64): Box @local? { Box(x + 3) }

main() {
    // (f return, g parameter) legal pairs: (~,~), (~,?), (!,!), (!,?), (?,?)
    let a1 = plainIntToBox ~> boxToInt
    let a2 = plainIntToBox ~> maybeBoxToInt
    let a3 = intToLocalBox ~> localBoxToInt
    let a4 = intToLocalBox ~> maybeBoxToInt
    let a5 = intToMaybeBox ~> maybeBoxToInt

    // f parameter modes
    let a6 = localBoxToLocalBox ~> localBoxToInt
    let a7 = maybeBoxToMaybeBox ~> maybeBoxToInt

    // g return modes
    let a8 = boxToInt ~> intToLocalBox2
    let a9 = boxToInt ~> intToMaybeBox2

    // The result keeps the non-local modes, so it is still usable as a plain function value.
    let plain1: ((Int64) -> Int64) = a1
    let plain2: ((Int64) -> Int64) = a2
    let plain3: ((Int64) -> Int64) = a3
    let plain4: ((Int64) -> Int64) = a4
    let plain5: ((Int64) -> Int64) = a5

    println("${plain1(1)} ${plain2(2)} ${plain3(3)} ${plain4(4)} ${plain5(5)}")

    // The result takes over f's parameter mode.
    let l6 = a6(Box(6) @local!)
    println("${l6}")
    let m7: Box @local? = Box(7)
    println("${a7(m7)} ${a7(Box(70))}")

    // The result takes over g's return mode.
    let l8: Box @local! = a8(Box(8))
    let m9: Box @local? = a9(Box(9))
    println("${l8.n} ${m9.n}")

    // Function object mode: composing @local? closures yields an @local? closure.
    let cap = 100
    let fh: ((Int64) -> Box) @local? = {x => Box(x + cap)}
    let gh: ((Box) -> Int64) @local? = {b => b.n}
    let oh = fh ~> gh
    let ohTyped: ((Int64) -> Int64) @local? = oh
    println("${ohTyped(1)}")

    // Chaining keeps working across modal and plain operands.
    let chain = intToLocalBox ~> localBoxToInt ~> plainIntToBox ~> boxToInt
    println("${chain(11)}")
}

/* SCAN
1 2 3 4 5
7
8 71
10 12
101
11
*/
