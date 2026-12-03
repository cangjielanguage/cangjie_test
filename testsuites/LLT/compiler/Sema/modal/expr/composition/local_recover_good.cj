// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %local %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f

open class Box {
    public var n: Int64
    init(n: Int64) { this.n = n }
    exclave init(this @local!, n: Int64) { this.n = n }
}

exclave func intToLocalBox(x: Int64): Box @local! { Box(x) }
func localBoxToInt(b: Box @local!): Int64 { b.n }

func call<T>(f: T): T { f }

// Passing a lambda to a generic call makes Sema synthesize the lambda and then check it again
// against the inferred target. Re-checking clears the lambda body, so an already synthesized
// modal composition must be recovered back to its binary form before it is synthesized again.
main() {
    let single = call({x: Int64 => (intToLocalBox ~> localBoxToInt)(x)})
    println("${single(1)}")

    let chained = call({x: Int64 => (intToLocalBox ~> localBoxToInt ~> intToLocalBox ~> localBoxToInt)(x)})
    println("${chained(2)}")
}

/* SCAN
1
2
*/
