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

exclave func intToLocalBox(x: Int64): Box @local! { Box(x) }
exclave func localBoxToInt(b: Box @local!): Int64 { b.n }
func maybeBoxToInt(b: Box @local?): Int64 { b.n }

let globalComposition = intToLocalBox ~> localBoxToInt

func fullDefault(f!: (Int64) -> Int64 = intToLocalBox ~> localBoxToInt): Int64 { f(4) }
func maybeDefault(f!: (Int64) -> Int64 = intToLocalBox ~> maybeBoxToInt): Int64 { f(5) }

class Holder {
    public let instanceComposition = intToLocalBox ~> localBoxToInt
    public static let staticComposition = intToLocalBox ~> localBoxToInt

    public func fullDefault(f!: (Int64) -> Int64 = intToLocalBox ~> localBoxToInt): Int64 { f(6) }
    public func maybeDefault(f!: (Int64) -> Int64 = intToLocalBox ~> maybeBoxToInt): Int64 { f(7) }
}

main() {
    let holder = Holder()
    println(globalComposition(1))
    println(holder.instanceComposition(2))
    println(Holder.staticComposition(3))
    println(fullDefault())
    println(maybeDefault())
    println(holder.fullDefault())
    println(holder.maybeDefault())
    let makeComposition = { => intToLocalBox ~> localBoxToInt }
    println(makeComposition()(8))
}

/* SCAN
1
2
3
4
5
6
7
8
*/
