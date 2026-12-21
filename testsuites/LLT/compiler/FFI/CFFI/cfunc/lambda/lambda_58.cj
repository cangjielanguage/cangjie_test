// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

enum E<T> {
    A | B(T)
}

class U<T> {
    func make(): CFunc<() -> Int64> {
        { => let e = E<T>.A; 0 }
    }
}

main(): Int64 {
    let f = U<Int64>().make()
    unsafe { println("r=${f()}") }
    0
}

/* SCAN
error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_58.cj:15:24:
   | 
15 |         { => let e = E<T>.A; 0 }
   |                        ^ 
   | 

1 error generated, 1 error printed.
*/
