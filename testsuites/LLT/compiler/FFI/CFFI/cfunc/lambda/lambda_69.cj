// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

class Box<T> where T <: CType {
    func make(): CFunc<(CPointer<T>) -> Int64> {
        { p: CPointer<T> => 0 }
    }
    func makeRead(): CFunc<(CPointer<T>) -> Int64> {
        { p: CPointer<T> => unsafe { p.read() }; 0 }
    }
    func makeInferredReturn(): CFunc<() -> CPointer<T>> {
        { => CPointer() }
    }
    func makeOmittedParam(): CFunc<(CPointer<T>) -> Int64> {
        { p => 0 }
    }
    func makeExplicitReturn(): CFunc<() -> CPointer<T>> {
        { => CPointer<T>() }
    }
    func makeBodyInferred(): CFunc<() -> Int64> {
        { =>
            let _: CPointer<T> = CPointer()
            0
        }
    }
}

main(): Int64 { 0 }

/* SCAN
error: parameter type of CFunc must be a concrete CType without generic parameters
  ==> lambda_69.cj:10:25:
   | 
10 |     func make(): CFunc<(CPointer<T>) -> Int64> {
   |                         ^^^^^^^^^^^ 
   | 

error: parameter type of CFunc must be a concrete CType without generic parameters
  ==> lambda_69.cj:13:29:
   | 
13 |     func makeRead(): CFunc<(CPointer<T>) -> Int64> {
   |                             ^^^^^^^^^^^ 
   | 

error: return type of CFunc must be a concrete CType without generic parameters
  ==> lambda_69.cj:16:44:
   | 
16 |     func makeInferredReturn(): CFunc<() -> CPointer<T>> {
   |                                            ^^^^^^^^^^^ 
   | 
   # note: return type is CPointer<Generics-T>

error: parameter type of CFunc must be a concrete CType without generic parameters
  ==> lambda_69.cj:19:37:
   | 
19 |     func makeOmittedParam(): CFunc<(CPointer<T>) -> Int64> {
   |                                     ^^^^^^^^^^^ 
   | 

error: return type of CFunc must be a concrete CType without generic parameters
  ==> lambda_69.cj:22:44:
   | 
22 |     func makeExplicitReturn(): CFunc<() -> CPointer<T>> {
   |                                            ^^^^^^^^^^^ 
   | 
   # note: return type is CPointer<Generics-T>

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_69.cj:11:14:
   | 
11 |         { p: CPointer<T> => 0 }
   |              ^^^^^^^^^^^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_69.cj:14:14:
   | 
14 |         { p: CPointer<T> => unsafe { p.read() }; 0 }
   |              ^^^^^^^^^^^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_69.cj:17:14:
   | 
17 |         { => CPointer() }
   |              ^^^^^^^^^^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_69.cj:20:11:
   | 
20 |         { p => 0 }
   |           ^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_69.cj:23:23:
   | 
23 |         { => CPointer<T>() }
   |                       ^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_69.cj:27:20:
   | 
27 |             let _: CPointer<T> = CPointer()
   |                    ^^^^^^^^^^^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_69.cj:27:34:
   | 
27 |             let _: CPointer<T> = CPointer()
   |                                  ^^^^^^^^^^ 
   | 

12 errors generated, 12 errors printed.
*/
