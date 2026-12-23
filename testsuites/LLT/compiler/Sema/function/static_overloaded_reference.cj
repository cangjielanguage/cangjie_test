// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

class C {
    func m(): Int64 { 1 }
    func m(i: Int64): Int64 { i }
    func m(s: String): Int64 { 0 }

    static func f() {
        let g: (Int64) -> Int64 = m
    }

    static func s(): () -> Int64 {
        return m
    }
}

main() {}

/* SCAN
error: 'm' is non-static member, cannot be accessed by static function 'f'
  ==> static_overloaded_reference.cj:15:35:
   | 
15 |         let g: (Int64) -> Int64 = m
   |                                   ^ 
   | 

error: 'm' is non-static member, cannot be accessed by static function 's'
  ==> static_overloaded_reference.cj:19:16:
   | 
19 |         return m
   |                ^ 
   | 

2 errors generated, 2 errors printed.
*/
