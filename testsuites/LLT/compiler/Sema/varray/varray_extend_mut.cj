// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %cmp_opt %f -o %output 2>&1 | compare %f

extend VArray<Int64, $2> {
    public mut func bump(): Unit {}
}

main() {}

/* SCAN
error: 'mut' modifier is illegal in extend body of 'VArray<Int64, $2>'
  ==> varray_extend_mut.cj:10:12:
   | 
10 |     public mut func bump(): Unit {}
   |            ^^^ 
   | 

1 error generated, 1 error printed.
*/
