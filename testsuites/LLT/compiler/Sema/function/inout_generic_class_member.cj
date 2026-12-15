// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

class Base {
    public var v: Int64 = 5
}

func poke<T>(x: T): Unit where T <: Base {
    var y = x
    let cf: CFunc<(CPointer<Int64>) -> Unit> = { p => unsafe { p.write(99) } }
    unsafe { cf(inout y.v) }
}

main() {
    let d = Base()
    poke(d)
    0
}

/* SCAN
error: the variable qualified by 'inout' cannot be directly or indirectly derived from an instance of a 'class'
  ==> inout_generic_class_member.cj:16:23:
   | 
16 |     unsafe { cf(inout y.v) }
   |                       ^ 
   | 

1 error generated, 1 error printed.
*/
