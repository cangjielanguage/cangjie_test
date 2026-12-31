// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

enum E<T> {
    A | A1(Int64) | B(T)
    static func makeUnqualifiedAndInferredQualified(): CFunc<() -> Int64> {
        { =>
            var e = A
            e = A1(1)
            e = E.A1(1)
            e = E.A
            0
        }
    }
    static func makeExplicitQualifiedPayload(): CFunc<() -> Int64> {
        { =>
            let _ = E<T>.A1(1)
            0
        }
    }
}

main(): Int64 { 0 }

/* SCAN
error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_64.cj:13:21:
   | 
13 |             var e = A
   |                     ^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_64.cj:14:17:
   | 
14 |             e = A1(1)
   |                 ^^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_64.cj:15:17:
   | 
15 |             e = E.A1(1)
   |                 ^^^^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_64.cj:16:17:
   | 
16 |             e = E.A
   |                 ^^^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_64.cj:22:23:
   | 
22 |             let _ = E<T>.A1(1)
   |                       ^ 
   | 

5 errors generated, 5 errors printed.
*/
