// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %n.cj -o %output 2>&1 |compare %f

// Assigning to a member of a global variable reads the variable.
class Box {
    public var x: Int64 = 0
}

let g1 = touch()
var g2 = Box()
var g3 = reassign()
var g4 = Box()

func touch(): Int64 {
    g2.x = 42
    return 1
}

// Assigning a global variable as a whole does not read it.
func reassign(): Int64 {
    g4 = Box()
    return 1
}

main() {}

// ASSERT: scan global/static variable 'g2' is used before initialization during initializing 'g1'
// ASSERT: scan-not 'g4'
// ASSERT: scan 1 error generated
