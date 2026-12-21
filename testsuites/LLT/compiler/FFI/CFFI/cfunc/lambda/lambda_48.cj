// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

interface I {
    static prop p: Int64 { get() { 7 } }
}

class C <: I {}

class D<T> where T <: I {
    func make(): CFunc<() -> Int64> {
        { => T.p }
    }
}

main(): Int64 {
    let f = D<C>().make()
    unsafe { println("r=${f()}") }
    0
}

/* SCAN
error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_48.cj:17:14:
   | 
17 |         { => T.p }
   |              ^^^ 
   | 

1 error generated, 1 error printed.
*/
