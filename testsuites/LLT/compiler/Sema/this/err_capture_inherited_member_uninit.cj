// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

open class Base {
    var bx: Int64 = 1
}

class C <: Base {
    var y: Int64
    public init() {
        let f = { => bx }
        y = f()
    }
}

main() {
    0
}

/* SCAN
error: 'bx' is not allowed to be accessed before all member variables are initialized
  ==> err_capture_inherited_member_uninit.cj:16:22:
   | 
16 |         let f = { => bx }
   |                      ^ 
   | 

1 error generated, 1 error printed.
*/
