// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

var g = S()

struct S {
    var x: Int64 = 0

    init() {}

    const init(v: Int64) {
        x = v
        this.x++
        g.x = 1
    }
}

main() {}

/* SCAN
error: expected 'const' expression
  ==> err_assign_named_receiver.cj:19:9:
   | 
19 |         g.x = 1
   |         ^^^^^^^ 
   | 

1 error generated, 1 error printed.
*/
