// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

import std.core

type Ptr<T> = CPointer<T>
type GenericCFuncAlias<T> = CFunc<(CPointer<T>) -> Int64>

func ptrArgAndCall<T>(cb: CFunc<(CPointer<T>) -> Int64>, p: CPointer<T>): Int64 where T <: CType {
    unsafe { cb(p) }
}

func ptrRet<T>(cb: CFunc<() -> CPointer<T>>): CPointer<T> where T <: CType {
    unsafe { cb() }
}

func nestedPtrArg<T>(cb: CFunc<(CPointer<CPointer<T>>) -> Int64>): Unit where T <: CType {}
func aliasPtrArg<T>(cb: CFunc<(Ptr<T>) -> Int64>): Unit where T <: CType {}
func qualifiedCFunc<T>(cb: core.CFunc<(CPointer<T>) -> Int64>): Unit where T <: CType {}

func ctorCast<T>(ptr: CPointer<Unit>): Unit where T <: CType {
    let _ = CFunc<(CPointer<T>) -> Int64>(ptr)
    let _ = core.CFunc<() -> CPointer<T>>(ptr)
}

func bareArg<T>(cb: CFunc<(T) -> Int64>): Unit where T <: CType {}
func bareRet<T>(cb: CFunc<() -> T>): Unit where T <: CType {}

main(): Int64 { 0 }

/* SCAN
error: parameter type of CFunc must be a concrete CType without generic parameters
  ==> lambda_68.cj:12:36:
   | 
12 | type GenericCFuncAlias<T> = CFunc<(CPointer<T>) -> Int64>
   |                                    ^^^^^^^^^^^ 
   | 

error: parameter type of CFunc must be a concrete CType without generic parameters
  ==> lambda_68.cj:14:34:
   | 
14 | func ptrArgAndCall<T>(cb: CFunc<(CPointer<T>) -> Int64>, p: CPointer<T>): Int64 where T <: CType {
   |                                  ^^^^^^^^^^^ 
   | 

error: return type of CFunc must be a concrete CType without generic parameters
  ==> lambda_68.cj:18:32:
   | 
18 | func ptrRet<T>(cb: CFunc<() -> CPointer<T>>): CPointer<T> where T <: CType {
   |                                ^^^^^^^^^^^ 
   | 
   # note: return type is CPointer<Generics-T>

error: parameter type of CFunc must be a concrete CType without generic parameters
  ==> lambda_68.cj:22:33:
   | 
22 | func nestedPtrArg<T>(cb: CFunc<(CPointer<CPointer<T>>) -> Int64>): Unit where T <: CType {}
   |                                 ^^^^^^^^^^^^^^^^^^^^^ 
   | 

error: parameter type of CFunc must be a concrete CType without generic parameters
  ==> lambda_68.cj:23:32:
   | 
23 | func aliasPtrArg<T>(cb: CFunc<(Ptr<T>) -> Int64>): Unit where T <: CType {}
   |                                ^^^^^^ 
   | 

error: parameter type of CFunc must be a concrete CType without generic parameters
  ==> lambda_68.cj:24:40:
   | 
24 | func qualifiedCFunc<T>(cb: core.CFunc<(CPointer<T>) -> Int64>): Unit where T <: CType {}
   |                                        ^^^^^^^^^^^ 
   | 

error: parameter type of CFunc must be a concrete CType without generic parameters
  ==> lambda_68.cj:27:20:
   | 
27 |     let _ = CFunc<(CPointer<T>) -> Int64>(ptr)
   |                    ^^^^^^^^^^^ 
   | 

error: return type of CFunc must be a concrete CType without generic parameters
  ==> lambda_68.cj:28:30:
   | 
28 |     let _ = core.CFunc<() -> CPointer<T>>(ptr)
   |                              ^^^^^^^^^^^ 
   | 
   # note: return type is CPointer<Generics-T>

error: arguments type of CFunc must be instantiated with CType
  ==> lambda_68.cj:31:28:
   | 
31 | func bareArg<T>(cb: CFunc<(T) -> Int64>): Unit where T <: CType {}
   |                            ^ 
   | 

error: return type of CFunc must be instantiated with CType
  ==> lambda_68.cj:32:33:
   | 
32 | func bareRet<T>(cb: CFunc<() -> T>): Unit where T <: CType {}
   |                                 ^ 
   | 
   # note: return type is Generics-T

10 errors generated, 10 errors printed.
*/
