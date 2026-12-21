// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %cmp_opt %f -o %output 2>&1 | compare %f

foreign func cfoo(a: VArray<Unit, $3>): Unit
@C
struct S { var a = VArray<Unit, $2>(repeat: ()) }
func requireCType<T>() where T <: CType {}

main(): Int64 {
    requireCType<VArray<Unit, $3>>()
    0
}

/* SCAN
error: arguments type of CFunc must be instantiated with CType
 ==> varray_unit_ctype.cj:9:19:
  | 
9 | foreign func cfoo(a: VArray<Unit, $3>): Unit
  |                   ^^^^^^^^^^^^^^^^^^^ 
  | 

error: member variable 'a' of struct 'S' with @C must be instantiated with CType
  ==> varray_unit_ctype.cj:11:16:
   | 
11 | struct S { var a = VArray<Unit, $2>(repeat: ()) }
   |                ^ 
   | 

error: generics type arguments do not match the constraint of '() -> Unit'
  ==> varray_unit_ctype.cj:15:18:
   | 
15 |     requireCType<VArray<Unit, $3>>()
   |                  ^ 
   | 
note: 'VArray<Unit, $3>' is not a subtype of 'Interface-CType'
  ==> varray_unit_ctype.cj:12:24:
   | 
12 | func requireCType<T>() where T <: CType {}
   |                        ^ 
   | 

3 errors generated, 3 errors printed.
*/
