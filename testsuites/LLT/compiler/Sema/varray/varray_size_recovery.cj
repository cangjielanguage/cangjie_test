// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %cmp_opt %f -o %output 2>&1 | compare %f

main() {
    var a: VArray<Int64, $
    var b: VArray<Int64, $1
    var c: Int64 = 1
    0
}

/* SCAN
error: expected an integer literal than or equal to 0 after '$' to specificate the size of 'VArray' type
  ==> varray_size_recovery.cj:10:26:
   | 
10 |     var a: VArray<Int64, $
   |                          ^ 
   | 

error: unclosed delimiter: '<'
  ==> varray_size_recovery.cj:11:28:
   | 
11 |     var b: VArray<Int64, $1
   |                  ~         ^ expected '>' here
   |                  |
   |                  to match this opening '<'
   | 

2 errors generated, 2 errors printed.
*/
