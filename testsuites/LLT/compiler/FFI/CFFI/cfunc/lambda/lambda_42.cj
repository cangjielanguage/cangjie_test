// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

class Box<T> {
    static prop p: Int64 {
        get() { 1 }
    }
    func make(): CFunc<() -> Int64> {
        { => p }
    }
}

main(): Int64 {
    let f = Box<Int64>().make()
    unsafe { println("r=${f()}") }
    0
}

/* SCAN
error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_42.cj:14:14:
   | 
14 |         { => p }
   |              ^ 
   | 

1 error generated, 1 error printed.
*/
