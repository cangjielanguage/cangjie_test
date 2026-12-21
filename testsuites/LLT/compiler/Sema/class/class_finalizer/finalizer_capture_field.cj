// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

var g: () -> Int64 = { => 0 }

class C {
    var x: Int64 = 1
    ~init() {
        g = { => x }
    }
}

main() {
    0
}

/* SCAN
error: 'x' cannot be captured in the finalizer
  ==> finalizer_capture_field.cj:14:18:
   | 
14 |         g = { => x }
   |                  ^ 
   | 

1 error generated, 1 error printed.
*/
