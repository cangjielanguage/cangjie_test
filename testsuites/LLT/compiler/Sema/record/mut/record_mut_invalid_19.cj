// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

struct S {
    var v: Int64 = 5
    mut func a(): Int64 { return v * 10 }
    mut func b(): Int64 {
        let c = a
        return c()
    }
}

main(): Int64 {
    var s = S()
    println("${s.b()}")
    return 0
}

/* SCAN
error: mutable function 'a' cannot be used alone as reference
  ==> record_mut_invalid_19.cj:13:17:
   | 
13 |         let c = a
   |                 ^ 
   | 
note: 'a' is a mutable funciton
  ==> record_mut_invalid_19.cj:11:14:
   | 
11 |     mut func a(): Int64 { return v * 10 }
   |              ^ 
   | 

1 error generated, 1 error printed.
*/
