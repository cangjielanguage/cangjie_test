// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

open class Base {
    static func wrap(f: CFunc<() -> Int64>): Int64 { 0 }
}

class Derived<T> <: Base {
    static func make(): CFunc<() -> Int64> {
        { =>
            wrap({ =>
                let _ = Option<T>.None
                0
            })
        }
    }
}

main(): Int64 { 0 }

/* SCAN
error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_67.cj:17:32:
   | 
17 |                 let _ = Option<T>.None
   |                                ^ 
   | 

1 error generated, 1 error printed.
*/
