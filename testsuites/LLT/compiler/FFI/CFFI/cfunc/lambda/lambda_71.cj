// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

import std.core

type Ptr<T> = CPointer<T>

func make<T>(): CFunc<() -> Int64> where T <: CType {
    { =>
        let x: CPointer<Int64> = CPointer<T>()
        let y: CPointer<Int64> = core.CPointer<T>()
        let z: CPointer<Int64> = Ptr<T>()
        if (x.isNull() && y.isNull() && z.isNull()) { 0 } else { 1 }
    }
}

main(): Int64 { 0 }

/* SCAN
error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_71.cj:15:43:
   | 
15 |         let x: CPointer<Int64> = CPointer<T>()
   |                                           ^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_71.cj:16:48:
   | 
16 |         let y: CPointer<Int64> = core.CPointer<T>()
   |                                                ^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_71.cj:17:34:
   | 
17 |         let z: CPointer<Int64> = Ptr<T>()
   |                                  ^^^^^^ 
   | 

3 errors generated, 3 errors printed.
*/
