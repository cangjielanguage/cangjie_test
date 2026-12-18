// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %cmp_opt %f -o %output 2>&1 | compare %f

type A = VArray<B, $1>
type B = A
main(): Int64 { println("main"); 0 }

/* SCAN
error: type cycle detected: 'A->B->A'
 ==> varray_alias_cycle.cj:9:1:
  | 
9 | type A = VArray<B, $1>
  | ^ 
  | 

error: type cycle detected: 'B->A->B'
  ==> varray_alias_cycle.cj:10:1:
   | 
10 | type B = A
   | ^ 
   | 

2 errors generated, 2 errors printed.
*/
