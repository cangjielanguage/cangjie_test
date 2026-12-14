// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %n.cj -o %output 2>&1 |compare %f

// Assigning to a subscript of a global variable reads the base expression.
let g1 = assign()
var g2: Array<Int64> = [0, 0]
let g3 = compound()
var g4: Array<Int64> = [0, 0]
let g5 = reassign()
var g6: Array<Int64> = [0, 0]
let g7 = memberSubscript()
var g8 = Holder()

class Holder {
    public var arr: Array<Int64> = [0]
}

func assign(): Int64 {
    g2[0] = 42
    return 1
}

func compound(): Int64 {
    g4[0] += 1
    return 1
}

// Assigning to a global variable as a whole does not read it.
func reassign(): Int64 {
    g6 = [0, 0]
    return 1
}

func memberSubscript(): Int64 {
    g8.arr[0] = 1
    return 1
}

main() {}

// ASSERT: scan global/static variable 'g2' is used before initialization during initializing 'g1'
// ASSERT: scan global/static variable 'g4' is used before initialization during initializing 'g3'
// ASSERT: scan global/static variable 'g8' is used before initialization during initializing 'g7'
// ASSERT: scan-not 'g6'
// ASSERT: scan 3 errors generated
