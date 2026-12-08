// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %local %f -Woff all %cmp_opt 2>&1

class F {
    init() {}
    init(this @local!) {
        exclave {}
    }
}
func halfReturn(): F @local? {
    let b: F @local? = F()
    b
}
main() {}

/* SCAN
error: cannot return this expression of @local? mode outside exclave
  ==> sema_internal_local_half_return.cj:17:5:
   | 
17 |     b
   |     ^ 
   | 

1 error generated, 1 error printed.
*/
