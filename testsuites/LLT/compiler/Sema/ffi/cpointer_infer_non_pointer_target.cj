// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

main(): Int64 {
    let p = CPointer<Int8>()
    let a: Array<Int64> = CPointer(p)
    return a.size
}

/* SCAN
error: 'CPointer' generic type cannot be inferred
  ==> cpointer_infer_non_pointer_target.cj:11:27:
   | 
11 |     let a: Array<Int64> = CPointer(p)
   |                           ^ 
   | 

1 error generated, 1 error printed.
*/
