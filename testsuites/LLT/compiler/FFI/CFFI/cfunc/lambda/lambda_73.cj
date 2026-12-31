// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

import std.core

type Ptr<T> = CPointer<T>

func id<U>(x: U): U { x }

struct Wrapper<U> {
    init(x: U) {}
}

class ArrParen<T> {
    static func arrEmpty(): CFunc<() -> Int64> {
        { => let _: Array<T> = ([]); 0 }
    }
    static func arrEmptyDouble(): CFunc<() -> Int64> {
        { => let _: Array<T> = (([])); 0 }
    }
    static func arrOptNone(): CFunc<() -> Int64> {
        { => let _ = ([Option<T>.None]); 0 }
    }
    static func arrOptNoneDouble(): CFunc<() -> Int64> {
        { => let _ = [((Option<T>.None))]; 0 }
    }
    static func arrNestedEmpty(): CFunc<() -> Int64> {
        { => let _: Array<Array<T>> = [([])]; 0 }
    }
    static func arrBareNone(): CFunc<() -> Int64> {
        { => let _: Array<Option<T>> = [(None)]; 0 }
    }
    static func arrIfEmpty(): CFunc<() -> Int64> {
        { => let _: Array<T> = (if (true) { [] } else { [] }); 0 }
    }
}

class CtorStaticParen<T> where T <: CType {
    static func s(): Int64 { 1 }

    static func ptrExplicit(): CFunc<() -> Int64> {
        { => let x: CPointer<Int64> = (CPointer<T>()); if (x.isNull()) { 0 } else { 1 } }
    }
    static func ptrQualified(): CFunc<() -> Int64> {
        { => let y: CPointer<Int64> = ((core.CPointer<T>())); if (y.isNull()) { 0 } else { 1 } }
    }
    static func ptrAlias(): CFunc<() -> Int64> {
        { => let z: CPointer<Int64> = (Ptr<T>()); if (z.isNull()) { 0 } else { 1 } }
    }
    static func ptrInferred(): CFunc<() -> Int64> {
        { => let _: CPointer<T> = (CPointer()); 0 }
    }
    static func arrCtor(): CFunc<() -> Int64> {
        { => let _ = (Array<T>()); 0 }
    }
    static func staticCall(): CFunc<() -> Int64> {
        { => let _ = (CtorStaticParen<T>.s)(); 0 }
    }
    static func staticCallDouble(): CFunc<() -> Int64> {
        { => let _ = ((CtorStaticParen<T>.s))(); 0 }
    }
}

enum E<T> {
    A | A1(Int64) | B(T)

    static func parenInferredEnums(): CFunc<() -> Int64> {
        { =>
            var e = (A)
            e = (A1(1))
            e = (E.A1(1))
            e = (E.A)
            0
        }
    }
    static func enumETA1(): CFunc<() -> Int64> {
        { => let _ = (E<T>.A1(1)); 0 }
    }
    static func callId(): CFunc<() -> Int64> {
        { => let v = A; let _ = (id(v)); 0 }
    }
    static func callWrapper(): CFunc<() -> Int64> {
        { => let v = A; let _ = (Wrapper(v)); 0 }
    }
}

main(): Int64 { 0 }

/* SCAN
error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_73.cj:21:21:
   | 
21 |         { => let _: Array<T> = ([]); 0 }
   |                     ^^^^^^^^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_73.cj:21:33:
   | 
21 |         { => let _: Array<T> = ([]); 0 }
   |                                 ^^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_73.cj:24:21:
   | 
24 |         { => let _: Array<T> = (([])); 0 }
   |                     ^^^^^^^^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_73.cj:24:34:
   | 
24 |         { => let _: Array<T> = (([])); 0 }
   |                                  ^^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_73.cj:27:31:
   | 
27 |         { => let _ = ([Option<T>.None]); 0 }
   |                               ^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_73.cj:30:32:
   | 
30 |         { => let _ = [((Option<T>.None))]; 0 }
   |                                ^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_73.cj:33:21:
   | 
33 |         { => let _: Array<Array<T>> = [([])]; 0 }
   |                     ^^^^^^^^^^^^^^^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_73.cj:33:41:
   | 
33 |         { => let _: Array<Array<T>> = [([])]; 0 }
   |                                         ^^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_73.cj:36:21:
   | 
36 |         { => let _: Array<Option<T>> = [(None)]; 0 }
   |                     ^^^^^^^^^^^^^^^^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_73.cj:36:42:
   | 
36 |         { => let _: Array<Option<T>> = [(None)]; 0 }
   |                                          ^^^^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_73.cj:39:21:
   | 
39 |         { => let _: Array<T> = (if (true) { [] } else { [] }); 0 }
   |                     ^^^^^^^^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_73.cj:39:45:
   | 
39 |         { => let _: Array<T> = (if (true) { [] } else { [] }); 0 }
   |                                             ^^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_73.cj:39:57:
   | 
39 |         { => let _: Array<T> = (if (true) { [] } else { [] }); 0 }
   |                                                         ^^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_73.cj:47:49:
   | 
47 |         { => let x: CPointer<Int64> = (CPointer<T>()); if (x.isNull()) { 0 } else { 1 } }
   |                                                 ^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_73.cj:50:55:
   | 
50 |         { => let y: CPointer<Int64> = ((core.CPointer<T>())); if (y.isNull()) { 0 } else { 1 } }
   |                                                       ^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_73.cj:53:40:
   | 
53 |         { => let z: CPointer<Int64> = (Ptr<T>()); if (z.isNull()) { 0 } else { 1 } }
   |                                        ^^^^^^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_73.cj:56:21:
   | 
56 |         { => let _: CPointer<T> = (CPointer()); 0 }
   |                     ^^^^^^^^^^^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_73.cj:56:36:
   | 
56 |         { => let _: CPointer<T> = (CPointer()); 0 }
   |                                    ^^^^^^^^^^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_73.cj:59:29:
   | 
59 |         { => let _ = (Array<T>()); 0 }
   |                             ^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_73.cj:62:23:
   | 
62 |         { => let _ = (CtorStaticParen<T>.s)(); 0 }
   |                       ^^^^^^^^^^^^^^^^^^^^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_73.cj:65:24:
   | 
65 |         { => let _ = ((CtorStaticParen<T>.s))(); 0 }
   |                        ^^^^^^^^^^^^^^^^^^^^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_73.cj:74:22:
   | 
74 |             var e = (A)
   |                      ^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_73.cj:75:18:
   | 
75 |             e = (A1(1))
   |                  ^^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_73.cj:76:18:
   | 
76 |             e = (E.A1(1))
   |                  ^^^^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_73.cj:77:18:
   | 
77 |             e = (E.A)
   |                  ^^^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_73.cj:82:25:
   | 
82 |         { => let _ = (E<T>.A1(1)); 0 }
   |                         ^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_73.cj:85:22:
   | 
85 |         { => let v = A; let _ = (id(v)); 0 }
   |                      ^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_73.cj:85:34:
   | 
85 |         { => let v = A; let _ = (id(v)); 0 }
   |                                  ^^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_73.cj:88:22:
   | 
88 |         { => let v = A; let _ = (Wrapper(v)); 0 }
   |                      ^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_73.cj:88:34:
   | 
88 |         { => let v = A; let _ = (Wrapper(v)); 0 }
   |                                  ^^^^^^^ 
   | 

30 errors generated, 30 errors printed.
*/
