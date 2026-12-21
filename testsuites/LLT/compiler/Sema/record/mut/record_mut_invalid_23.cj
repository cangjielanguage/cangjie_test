// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

struct S {
    var v: Int64 = 5
    mut func a(): Int64 { return v * 10 }
    static let g: () -> Int64 = { => let c = a; 0 }
}

main(): Int64 { 0 }

/* SCAN
error: invalid use of non-static member 'a' in static lambda expression
  ==> record_mut_invalid_23.cj:12:46:
   | 
12 |     static let g: () -> Int64 = { => let c = a; 0 }
   |                                              ^ 
   | 

1 error generated, 1 error printed.
*/
