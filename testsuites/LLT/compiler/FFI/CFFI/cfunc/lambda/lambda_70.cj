// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

@C
func cGeneric<T>(p: CPointer<T>): CPointer<T> where T <: CType {
    p
}

class Box<T> where T <: CType {
    static func emptyArray(): CFunc<() -> Int64> {
        { =>
            let _: Array<T> = []
            0
        }
    }
    static func nonEmptyArray(): CFunc<() -> Int64> {
        { =>
            let _ = [Option<T>.None]
            0
        }
    }
    static func throwingPointerReturn(): CFunc<() -> CPointer<T>> {
        { => throw Exception() }
    }
}

main(): Int64 { 0 }

/* SCAN
error: CFunc cannot have type parameters
  ==> lambda_70.cj:10:14:
   | 
10 | func cGeneric<T>(p: CPointer<T>): CPointer<T> where T <: CType {
   |              ^ 
   | 

error: parameter type of CFunc must be a concrete CType without generic parameters
  ==> lambda_70.cj:10:18:
   | 
10 | func cGeneric<T>(p: CPointer<T>): CPointer<T> where T <: CType {
   |                  ^^^^^^^^^^^^^^ 
   | 

error: return type of CFunc must be a concrete CType without generic parameters
  ==> lambda_70.cj:10:35:
   | 
10 | func cGeneric<T>(p: CPointer<T>): CPointer<T> where T <: CType {
   |                                   ^^^^^^^^^^^ 
   | 
   # note: return type is CPointer<Generics-T>

error: return type of CFunc must be a concrete CType without generic parameters
  ==> lambda_70.cj:27:54:
   | 
27 |     static func throwingPointerReturn(): CFunc<() -> CPointer<T>> {
   |                                                      ^^^^^^^^^^^ 
   | 
   # note: return type is CPointer<Generics-T>

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_70.cj:17:20:
   | 
17 |             let _: Array<T> = []
   |                    ^^^^^^^^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_70.cj:17:31:
   | 
17 |             let _: Array<T> = []
   |                               ^^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_70.cj:23:29:
   | 
23 |             let _ = [Option<T>.None]
   |                             ^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_70.cj:28:9:
   | 
28 |         { => throw Exception() }
   |         ^^^^^^^^^^^^^^^^^^^^^^^^ 
   | 

8 errors generated, 8 errors printed.
*/
