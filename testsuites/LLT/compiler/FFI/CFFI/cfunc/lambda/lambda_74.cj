// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

open class Base {
    static func wrap(f: CFunc<() -> Int64>): Int64 { 0 }
}

class ParenLambda<T> <: Base where T <: CType {
    func optNone(): CFunc<() -> Int64> {
        ({ => Option<T>.None; 0 })
    }
    func omittedParam(): CFunc<(CPointer<T>) -> Int64> {
        ({ p => 0 })
    }
    func inferredPtr(): CFunc<() -> CPointer<T>> {
        ({ => (CPointer()) })
    }
    func throwRet(): CFunc<() -> CPointer<T>> {
        ({ => throw Exception() })
    }
    func wrapped(): CFunc<() -> Int64> {
        { => wrap(({ => Option<T>.None; 0 })) }
    }
}

func parenFuncType<T>(cb: CFunc<(((CPointer<T>) -> Int64))>): Unit where T <: CType {}
func parenArgRetType<T>(cb: CFunc<((CPointer<T>)) -> (CPointer<T>)>): Unit where T <: CType {}

@C
func cParen<T>(p: (CPointer<T>)): (CPointer<T>) where T <: CType {
    p
}

main(): Int64 { 0 }

/* SCAN
error: CFunc cannot have type parameters
  ==> lambda_74.cj:35:12:
   | 
35 | func cParen<T>(p: (CPointer<T>)): (CPointer<T>) where T <: CType {
   |            ^ 
   | 

error: parameter type of CFunc must be a concrete CType without generic parameters
  ==> lambda_74.cj:17:33:
   | 
17 |     func omittedParam(): CFunc<(CPointer<T>) -> Int64> {
   |                                 ^^^^^^^^^^^ 
   | 

error: return type of CFunc must be a concrete CType without generic parameters
  ==> lambda_74.cj:20:37:
   | 
20 |     func inferredPtr(): CFunc<() -> CPointer<T>> {
   |                                     ^^^^^^^^^^^ 
   | 
   # note: return type is CPointer<Generics-T>

error: return type of CFunc must be a concrete CType without generic parameters
  ==> lambda_74.cj:23:34:
   | 
23 |     func throwRet(): CFunc<() -> CPointer<T>> {
   |                                  ^^^^^^^^^^^ 
   | 
   # note: return type is CPointer<Generics-T>

error: parameter type of CFunc must be a concrete CType without generic parameters
  ==> lambda_74.cj:31:36:
   | 
31 | func parenFuncType<T>(cb: CFunc<(((CPointer<T>) -> Int64))>): Unit where T <: CType {}
   |                                    ^^^^^^^^^^^ 
   | 

error: parameter type of CFunc must be a concrete CType without generic parameters
  ==> lambda_74.cj:32:36:
   | 
32 | func parenArgRetType<T>(cb: CFunc<((CPointer<T>)) -> (CPointer<T>)>): Unit where T <: CType {}
   |                                    ^^^^^^^^^^^^^ 
   | 

error: return type of CFunc must be a concrete CType without generic parameters
  ==> lambda_74.cj:32:54:
   | 
32 | func parenArgRetType<T>(cb: CFunc<((CPointer<T>)) -> (CPointer<T>)>): Unit where T <: CType {}
   |                                                      ^^^^^^^^^^^^^ 
   | 
   # note: return type is CPointer<Generics-T>

error: parameter type of CFunc must be a concrete CType without generic parameters
  ==> lambda_74.cj:35:16:
   | 
35 | func cParen<T>(p: (CPointer<T>)): (CPointer<T>) where T <: CType {
   |                ^^^^^^^^^^^^^^^^ 
   | 

error: return type of CFunc must be a concrete CType without generic parameters
  ==> lambda_74.cj:35:35:
   | 
35 | func cParen<T>(p: (CPointer<T>)): (CPointer<T>) where T <: CType {
   |                                   ^^^^^^^^^^^^^ 
   | 
   # note: return type is CPointer<Generics-T>

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_74.cj:15:22:
   | 
15 |         ({ => Option<T>.None; 0 })
   |                      ^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_74.cj:18:12:
   | 
18 |         ({ p => 0 })
   |            ^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_74.cj:21:16:
   | 
21 |         ({ => (CPointer()) })
   |                ^^^^^^^^^^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_74.cj:24:10:
   | 
24 |         ({ => throw Exception() })
   |          ^^^^^^^^^^^^^^^^^^^^^^^^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_74.cj:27:32:
   | 
27 |         { => wrap(({ => Option<T>.None; 0 })) }
   |                                ^ 
   | 

14 errors generated, 14 errors printed.
*/
