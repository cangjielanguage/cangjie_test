// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %cmp_opt -o %n.%suffix %f 2>&1 | compare %f

type MyF = Float64

type U8 = UInt8

type A = Int64

type BA = A

main(): Int64 {
    var v: Float64 = 1.0
    let r = MyF(inout v)
    var x: Int64 = 5
    let u = U8(inout x)
    let y = A(inout x)
    let b = BA(inout x)
    if (r == 0.0 || u == 0 || y + b == 0) {
        return 1
    }
    return 0
}

/* SCAN
error: 'inout' can only be used in a 'CFunc' calling
  ==> inout_numeric_type_alias.cj:19:17:
   | 
19 |     let r = MyF(inout v)
   |                 ^^^^^^^ 
   | 

error: 'inout' can only be used in a 'CFunc' calling
  ==> inout_numeric_type_alias.cj:21:16:
   | 
21 |     let u = U8(inout x)
   |                ^^^^^^^ 
   | 

error: 'inout' can only be used in a 'CFunc' calling
  ==> inout_numeric_type_alias.cj:22:15:
   | 
22 |     let y = A(inout x)
   |               ^^^^^^^ 
   | 

error: 'inout' can only be used in a 'CFunc' calling
  ==> inout_numeric_type_alias.cj:23:16:
   | 
23 |     let b = BA(inout x)
   |                ^^^^^^^ 
   | 

4 errors generated, 4 errors printed.
*/
