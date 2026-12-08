// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %local %f -o %output
// EXEC: %run %output

main(): Int64 {
    let x: String @local! = "A"
    let tuple = (x, (("Hello")), ((42)), ((true)))
    let first: String @local! = tuple[0]
    let full: (String, String, Int64, Bool) @local! = tuple
    let p = full[0]
    let text: String @local! = full[1]
    let number: Int64 @local! = full[2]
    let flag: Bool @local! = full[3]
    if (first != "A" || x != "A" || text != "Hello" || number != 42 || !flag) {
        return 1
    }
    0
}
