// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %local %cmp_opt %f -o %output -Woff all 2>&1 | compare %f

interface I {}
struct S <: I & Copyable {
    var v: Int64 = 0
    init() {}
    exclave init(this @ local!) {}
}

class Holder {
    var f: I
    exclave init(this @ local!) {
        f = S() @ local!
    }
}

func assignHeapValue(holder: Holder @local!) {
    let value = S()
    holder.f = value
}

main() {}

/* SCAN
error: cannot assign @~local expression to expression of 'Interface-I @local!' type
  ==> sema_bad_local_assignment_mode.cj:25:5:
   | 
25 |     holder.f = value
   |     ^^^^^^^^^^^^^^^^ 
   | 

1 error generated, 1 error printed.
*/
