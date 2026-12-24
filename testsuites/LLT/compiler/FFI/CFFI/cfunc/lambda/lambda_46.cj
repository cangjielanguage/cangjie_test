// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

open class P<V> {
    public static func s(x: Int64): Int64 { x + 1 }
}

class D<T> <: P<Int64> {
    func make(): CFunc<(Int64) -> Int64> {
        { x: Int64 => D<T>.s(x) }
    }
}

main(): Int64 {
    let f = D<String>().make()
    unsafe { println("r=${f(5)}") }
    0
}

/* SCAN
error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_46.cj:15:23:
   | 
15 |         { x: Int64 => D<T>.s(x) }
   |                       ^^^^^^ 
   | 

1 error generated, 1 error printed.
*/
