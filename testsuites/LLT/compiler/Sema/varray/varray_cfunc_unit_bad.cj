// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %cmp_opt %f -o %output 2>&1 | compare %f

import std.core
import std.core as renamedCore
import std.core.CFunc as Callback

foreign func takeUnit(value: Unit): Unit
foreign func takeArray(value: VArray<VArray<Unit, $2>, $2>): Unit
func requireCType<T>() where T <: CType {}
func qualifiedParam(cb: core.CFunc<(VArray<Unit, $2>) -> Unit>) {}
func qualifiedReturn(cb: core.CFunc<() -> VArray<Int64, $2>>) {}
func packageAliasParam(cb: renamedCore.CFunc<(VArray<Unit, $2>) -> Unit>) {}
func importAliasParam(cb: Callback<(VArray<Unit, $2>) -> Unit>) {}
type InvalidCallback = core.CFunc<() -> VArray<Int64, $2>>

main() {
    requireCType<CFunc<(Unit) -> Unit>>()
    let _ = CFunc<(VArray<Unit, $2>) -> Unit>(CPointer<Unit>())
    let _ = core.CFunc<() -> VArray<Int64, $2>>(CPointer<Unit>())
    let _ = renamedCore.CFunc<() -> VArray<Int64, $2>>(CPointer<Unit>())
    let _ = Callback<() -> VArray<Int64, $2>>(CPointer<Unit>())
}

/* SCAN
error: CFunc cannot have arguments of type Unit
  ==> varray_cfunc_unit_bad.cj:13:23:
   | 
13 | foreign func takeUnit(value: Unit): Unit
   |                       ^^^^^^^^^^^ 
   | 

error: arguments type of CFunc must be instantiated with CType
  ==> varray_cfunc_unit_bad.cj:14:24:
   | 
14 | foreign func takeArray(value: VArray<VArray<Unit, $2>, $2>): Unit
   |                        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ 
   | 

error: arguments type of CFunc must be instantiated with CType
  ==> varray_cfunc_unit_bad.cj:16:37:
   | 
16 | func qualifiedParam(cb: core.CFunc<(VArray<Unit, $2>) -> Unit>) {}
   |                                     ^^^^^^^^^^^^^^^^ 
   | 

error: return type of CFunc cannot be 'VArray' type
  ==> varray_cfunc_unit_bad.cj:17:43:
   | 
17 | func qualifiedReturn(cb: core.CFunc<() -> VArray<Int64, $2>>) {}
   |                                           ^^^^^^^^^^^^^^^^^ 
   | 

error: arguments type of CFunc must be instantiated with CType
  ==> varray_cfunc_unit_bad.cj:18:47:
   | 
18 | func packageAliasParam(cb: renamedCore.CFunc<(VArray<Unit, $2>) -> Unit>) {}
   |                                               ^^^^^^^^^^^^^^^^ 
   | 

error: arguments type of CFunc must be instantiated with CType
  ==> varray_cfunc_unit_bad.cj:19:37:
   | 
19 | func importAliasParam(cb: Callback<(VArray<Unit, $2>) -> Unit>) {}
   |                                     ^^^^^^^^^^^^^^^^ 
   | 

error: return type of CFunc cannot be 'VArray' type
  ==> varray_cfunc_unit_bad.cj:20:41:
   | 
20 | type InvalidCallback = core.CFunc<() -> VArray<Int64, $2>>
   |                                         ^^^^^^^^^^^^^^^^^ 
   | 

error: CFunc cannot have arguments of type Unit
  ==> varray_cfunc_unit_bad.cj:23:25:
   | 
23 |     requireCType<CFunc<(Unit) -> Unit>>()
   |                         ^^^^ 
   | 

error: generics type arguments do not match the constraint of '() -> Unit'
  ==> varray_cfunc_unit_bad.cj:23:18:
   | 
23 |     requireCType<CFunc<(Unit) -> Unit>>()
   |                  ^ 
   | 
note: 'CFunc<(Unit) -> Unit>' is not a subtype of 'Interface-CType'
  ==> varray_cfunc_unit_bad.cj:15:24:
   | 
15 | func requireCType<T>() where T <: CType {}
   |                        ^ 
   | 

error: arguments type of CFunc must be instantiated with CType
  ==> varray_cfunc_unit_bad.cj:24:20:
   | 
24 |     let _ = CFunc<(VArray<Unit, $2>) -> Unit>(CPointer<Unit>())
   |                    ^^^^^^^^^^^^^^^^ 
   | 

error: return type of CFunc cannot be 'VArray' type
  ==> varray_cfunc_unit_bad.cj:25:30:
   | 
25 |     let _ = core.CFunc<() -> VArray<Int64, $2>>(CPointer<Unit>())
   |                              ^^^^^^^^^^^^^^^^^ 
   | 

error: return type of CFunc cannot be 'VArray' type
  ==> varray_cfunc_unit_bad.cj:26:37:
   | 
26 |     let _ = renamedCore.CFunc<() -> VArray<Int64, $2>>(CPointer<Unit>())
   |                                     ^^^^^^^^^^^^^^^^^ 
   | 

error: return type of CFunc cannot be 'VArray' type
  ==> varray_cfunc_unit_bad.cj:27:28:
   | 
27 |     let _ = Callback<() -> VArray<Int64, $2>>(CPointer<Unit>())
   |                            ^^^^^^^^^^^^^^^^^ 
   | 

13 errors generated, 13 errors printed.
*/
