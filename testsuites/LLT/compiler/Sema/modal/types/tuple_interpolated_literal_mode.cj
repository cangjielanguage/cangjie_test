// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %local %f -o %output
// EXEC: %run %output

main(): Int64 {
    let number = 42
    let heapTuple = ("A", (("A${number}")))
    let heap: (String, String) = heapTuple
    let x: String @local! = "A"
    let localTuple = (x, (("${x}${number}")))
    let full: (String, String) @local! = localTuple
    let text: String @local! = full[1]
    if (heap[1] != "A42" || text != "A42") {
        return 1
    }
    0
}
