// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

enum E<T> {
    A | B(T)
    static func make(): CFunc<() -> Int64> {
        { => let e = A; 0 }
    }
}

main(): Int64 {
    let f = E<Int64>.make()
    unsafe { println("r=${f()}") }
    0
}

/* SCAN
error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_59.cj:12:22:
   | 
12 |         { => let e = A; 0 }
   |                      ^ 
   | 

1 error generated, 1 error printed.
*/
