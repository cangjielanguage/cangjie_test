// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %cmp_opt %f -o %output 2>&1 | compare %f

class Early {
    let n: Int64
    init() {
        (this).read()
        n = 1
    }
    func read(): Int64 { n }
}
main() {}

/* SCAN
error: 'read' is not allowed to be accessed before all member variables are initialized
  ==> receiver_before_init.cj:12:9:
   | 
12 |         (this).read()
   |         ^ 
   | 

1 error generated, 1 error printed.
*/
