// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

func id<U>(x: U): U { x }

struct Wrapper<U> {
    init(x: U) {}
}

enum E<T> {
    A | B(T)
    static func makeInferredCalls(): CFunc<() -> Int64> {
        { =>
            let v = A
            let _ = id(v)
            let _ = Wrapper(v)
            0
        }
    }
}

main(): Int64 { 0 }

/* SCAN
error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_65.cj:19:21:
   | 
19 |             let v = A
   |                     ^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_65.cj:20:21:
   | 
20 |             let _ = id(v)
   |                     ^^ 
   | 

error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_65.cj:21:21:
   | 
21 |             let _ = Wrapper(v)
   |                     ^^^^^^^ 
   | 

3 errors generated, 3 errors printed.
*/
