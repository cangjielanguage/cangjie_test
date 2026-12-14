// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %n.cj -o %output 2>&1 |compare %f

// Global variables declared by a pattern are checked before their declaration is visited.
class Box {
    public let v: Int64 = 42
}

let g1 = readA()
let (a, b) = (Box(), 1)

func readA(): Int64 {
    a.v
}

main() {}

// ASSERT: scan global/static variable 'a' is used before initialization during initializing 'g1'
// ASSERT: scan 1 error generated
