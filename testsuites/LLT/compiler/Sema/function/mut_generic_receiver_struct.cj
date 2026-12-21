// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

struct S {
    public var n: Int64 = 0
    public mut func bump(): Unit {
        let cf: CFunc<(CPointer<Int64>) -> Unit> = { p => unsafe { p.write(99) } }
        unsafe { cf(inout n) }
    }
}

class Base {
    public var s: S = S()
}

func poke<T>(x: T): Unit where T <: Base {
    var y = x
    y.s.bump()
}

main() {
    let d = Base()
    poke(d)
    0
}

/* SCAN
error: the variable qualified by 'inout' cannot be directly or indirectly derived from an instance of a 'class'
  ==> mut_generic_receiver_struct.cj:23:5:
   | 
23 |     y.s.bump()
   |     ^ 
   | 

1 error generated, 1 error printed.
*/
