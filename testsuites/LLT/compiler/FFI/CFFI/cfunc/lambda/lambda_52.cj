// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

class Foo {
    public static func g<U>(x: Int64): Int64 { x }
}

class E<T> {
    func make(): CFunc<(Int64) -> Int64> {
        { x: Int64 => Foo.g<T>(x) }
    }
}

main(): Int64 {
    let f = E<Int64>().make()
    unsafe { println("r=${f(5)}") }
    0
}

/* SCAN
error: cannot capture generic parameter 'T' in CFunc lambda expression
  ==> lambda_52.cj:15:29:
   | 
15 |         { x: Int64 => Foo.g<T>(x) }
   |                             ^ 
   | 

1 error generated, 1 error printed.
*/
