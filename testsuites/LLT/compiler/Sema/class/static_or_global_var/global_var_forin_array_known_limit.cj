// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Known limitation: Counter.next is never called when iterating an Array<Int64>,
// but it is still treated as a possible target of Iterator<Int64>.next.

// EXEC: %compiler %cmp_opt %n.cj -o %output 2>&1 | compare %f

let total = sumAll([1, 2, 3])
let base = 10

func sumAll(a: Array<Int64>): Int64 {
    var s = 0
    for (x in a) {
        s += x
    }
    s
}

class Counter <: Iterator<Int64> {
    public func next(): Option<Int64> {
        Some(base)
    }
}

main() {
    println(total)
}

// ASSERT: scan global/static variable 'base' is used before initialization during initializing 'total'
// ASSERT: scan 1 error generated
