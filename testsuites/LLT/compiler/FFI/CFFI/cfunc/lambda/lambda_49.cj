// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

class Box<T> {
    public static func s(x: Int64): Int64 { x + 1 }
    func make(): CFunc<(Int64) -> Int64> {
        { v: Int64 =>
            func local<U>(y: Int64): Int64 { Box<T>.s(y) }
            local<Int64>(v)
        }
    }
}

main(): Int64 {
    let f = Box<Int64>().make()
    unsafe { println("r=${f(5)}") }
    0
}

/* SCAN
error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_49.cj:13:46:
   | 
13 |             func local<U>(y: Int64): Int64 { Box<T>.s(y) }
   |                                              ^^^^^^^^ 
   | 

1 error generated, 1 error printed.
*/
