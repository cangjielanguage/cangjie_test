// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %local %cmp_opt %f -o %output -Woff all 2>&1 | compare %f

func assignCaptured() {
    var view: String @local? = "a"
    @local? func update() {
        let next: String @local! = "b"
        view = next
    }
    update()
}

func assignUncaptured() {
    var view: String @local? = "a"
    let next: String @local! = "b"
    view = next
}

main() {}

/* SCAN
error: cannot assign internal @local! expression to expression of 'external Struct-String @local?' type
  ==> capture_half_var_assign_message.cj:13:9:
   | 
13 |         view = next
   |         ^^^^^^^^^^^ 
   | 

1 error generated, 1 error printed.
*/
