// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

open class Base {
    var bx: Int64 = 1
}

open class C <: Base {
    var y: Int64 = 2
    public init() {
        let f = { => bx }
        y = f()
    }
}

open class D <: Base {
    public init() {
        let f = { => bx }
        println(f())
    }
}

main() {
    0
}

/* SCAN
error: 'this' is not allowed to be captured in constructor of inheritable class
  ==> err_capture_inherited_member.cj:16:22:
   | 
16 |         let f = { => bx }
   |                      ^ 
   | 

error: 'this' is not allowed to be captured in constructor of inheritable class
  ==> err_capture_inherited_member.cj:23:22:
   | 
23 |         let f = { => bx }
   |                      ^ 
   | 

2 errors generated, 2 errors printed.
*/
