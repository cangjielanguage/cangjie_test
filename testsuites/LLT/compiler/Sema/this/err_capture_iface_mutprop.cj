// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

interface I {
    mut prop p: Int64 {
        get() {
            0
        }
        set(v) {}
    }
}

struct S <: I {
    public init() {
        let h = { => println(p) }
        h()
    }
}

main() {
    var s = S()
    0
}

/* SCAN
error: 'this' is not allowed to be captured in constructor of struct
  ==> err_capture_iface_mutprop.cj:20:30:
   | 
20 |         let h = { => println(p) }
   |                              ^ 
   | 

1 error generated, 1 error printed.
*/
