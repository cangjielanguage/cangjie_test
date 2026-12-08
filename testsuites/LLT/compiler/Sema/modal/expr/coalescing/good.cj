// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %local %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
import std.core

class A {
    var n: Int64
    init(n: Int64) { this.n = n }
    exclave init(this @local!, n: Int64) { this.n = n }
    func value(this @local?): Int64 { n }
}

exclave func use(o: Option<A> @local!): A @local! {
    o ?? A(0)
}

exclave func orZero(n: Option<Int64> @local!): Int64 {
    n ?? 0
}

func toAny(o: Option<Int64> @local!): Any {
    o ?? 0
}

func coalesceIf(flag: Bool, fallback: A @local!): Int64 {
    let empty: Option<A> @local! = None
    let result = empty ?? (if (flag) { fallback } else { A(0) @local! })
    result.value()
}

func coalesceHeapFallback(): Int64 {
    let empty: Option<A> @local! = None
    let heap = A(3)
    let result = empty ?? heap
    result.value()
}

func coalesceLocalFallback(): Int64 {
    let empty: Option<A> = None
    let localValue = A(4) @local!
    let result = empty ?? localValue
    result.value()
}

main() {
    let o: Option<A> @local! = A(1) @local!
    let n: Option<Int64> @local! = None<Int64>
    let _ = core.Option<Int64>.None
    let x = use(o)
    let y = orZero(n)
    let _: Any = toAny(Some(2))
    println("${x.n} ${y}")
    println("${coalesceIf(true, x)} ${coalesceIf(false, x)}")
    println("${coalesceHeapFallback()} ${coalesceLocalFallback()}")
}

/* SCAN
1 0
1 0
3 4
*/
