// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt -O0 %f -o %output
// RUN-EXEC-PIPE: %run %output 2>&1 | compare %f
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// RUN-EXEC-PIPE: %run %output 2>&1 | compare %f
// ASSERT: scan r=28,132,15

class Box<T> {
    func makeCapturing(): CFunc<(Int64) -> Int64> {
        { x: Int64 =>
            var acc = x
            func bump(d: Int64): Int64 { acc += d; acc }
            let base = x * 2
            let addBase = { d: Int64 => d + base }
            bump(2) + bump(3) + addBase(1)
        }
    }

    func makeRecursiveAndMultiUse(): CFunc<(Int64) -> Int64> {
        { x: Int64 =>
            func fact(n: Int64): Int64 {
                if (n <= 1) { 1 } else { n * fact(n - 1) }
            }
            let dbl = { v: Int64 => v * 2 }
            fact(x) + dbl(x) + dbl(1)
        }
    }

    func makeEscapedLocal(): CFunc<(Int64) -> Int64> {
        { x: Int64 =>
            func addTen(v: Int64): Int64 { v + 10 }
            let f: (Int64) -> Int64 = addTen
            f(x)
        }
    }
}

main(): Int64 {
    let b = Box<Int64>()
    let f1 = b.makeCapturing()
    let f2 = b.makeRecursiveAndMultiUse()
    let f3 = b.makeEscapedLocal()
    unsafe { println("r=${f1(5)},${f2(5)},${f3(5)}") }
    0
}
