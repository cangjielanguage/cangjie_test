// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

func makeOuter(): CFunc<() -> Int64> {
    { =>
        func local<U>(x: U): U {
            let _: CFunc<() -> Int64> = { =>
                let _ = Option<U>.None
                0
            }
            x
        }
        local(1)
    }
}

func makeTopLevel<T>(): CFunc<() -> Int64> {
    { =>
        let _ = Option<T>.None
        0
    }
}

main(): Int64 { 0 }

/* SCAN
error: cannot capture generic parameter 'U' in CFunc lambda expression
  ==> lambda_66.cj:13:32:
   | 
13 |                 let _ = Option<U>.None
   |                                ^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_66.cj:24:24:
   | 
24 |         let _ = Option<T>.None
   |                        ^ 
   | 

2 errors generated, 2 errors printed.
*/
