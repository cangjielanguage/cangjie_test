// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler -O0 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
8,9,21,12
*/
// EXEC: %compiler -O2 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
8,9,21,12
*/
// EXEC: %compiler -O2 -g %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
8,9,21,12
*/

const K = 7
var order: Int64 = 0
var first = record(1, forward(2))
var second = record(2, relay())
var third = sibling()

func record(step: Int64, closure: (Int64) -> Int64): (Int64) -> Int64 {
    order = order * 10 + step
    return closure
}

func forward(depth: Int64): (Int64) -> Int64 {
    if (depth == 0) {
        return holder()
    }
    return backward(depth - 1)
}

func backward(depth: Int64): (Int64) -> Int64 {
    if (depth == 0) {
        return holder()
    }
    return forward(depth - 1)
}

func relay(): (Int64) -> Int64 { return forward(1) }

func holder(): (Int64) -> Int64 {
    const offset = K
    const closure = { x: Int64 => x + offset }
    return closure
}

func sibling(): (Int64) -> Int64 {
    const closure = { x: Int64 => x * K }
    return closure
}

main() {
    // Traverse the recursive function graph without looping, initialize
    // shared local constants once, and preserve the global side-effect order.
    println("${first(1)},${second(2)},${third(3)},${order}")
}
