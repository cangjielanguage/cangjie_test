// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

struct S {
    var v: Int64 = 5
    mut func a(): Int64 { return v * 10 }
    static func s(): Int64 {
        let c = a
        return 0
    }
}

main(): Int64 { 0 }

/* SCAN
error: 'a' is non-static member, cannot be accessed by static function 's'
  ==> record_mut_invalid_22.cj:13:17:
   | 
13 |         let c = a
   |                 ^ 
   | 

1 error generated, 1 error printed.
*/
