// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

class Box<T> {
    init() {}
}

class E<T> {
    func make(): CFunc<() -> Unit> {
        { =>
            let b: Box<T> = Box<T>()
            b
        }
    }
}

main(): Int64 {
    let f = E<Int64>().make()
    unsafe { f() }
    0
}

/* SCAN
error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_55.cj:16:20:
   | 
16 |             let b: Box<T> = Box<T>()
   |                    ^^^^^^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_55.cj:16:33:
   | 
16 |             let b: Box<T> = Box<T>()
   |                                 ^ 
   | 

2 errors generated, 2 errors printed.
*/
