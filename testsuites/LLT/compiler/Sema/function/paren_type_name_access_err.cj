// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %cmp_opt -o %n.%suffix %f 2>&1 | compare %f

import std.math

main(): Int64 {
    let b = (math).sqrt(4.0)
    if (b != 2.0) {
        return 1
    }
    return 0
}

/* SCAN
error: package name cannot be referred independently
  ==> paren_type_name_access_err.cj:12:14:
   | 
12 |     let b = (math).sqrt(4.0)
   |              ^^^^ 
   | 

1 error generated, 1 error printed.
*/
