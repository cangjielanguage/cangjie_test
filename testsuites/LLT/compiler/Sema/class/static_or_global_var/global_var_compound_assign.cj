// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %n.cj -o %output 2>&1 |compare %f

// A compound assignment to a global variable reads it before writing.
let g1 = add()
var g2: Int64 = 1
let g3 = inc()
var g4: Int64 = 1
let g5 = sub()
var g6: Int64 = 1
let g7 = dec()
var g8: Int64 = 1
let g9 = assign()
var g10: Int64 = 1
let g11 = append()
var g12: String = "s"

func add(): Int64 {
    g2 += 1
    return 1
}

func inc(): Int64 {
    g4++
    return 1
}

func sub(): Int64 {
    g6 -= 1
    return 1
}

func dec(): Int64 {
    g8--
    return 1
}

// Assigning to a global variable as a whole does not read it.
func assign(): Int64 {
    g10 = 1
    return 1
}

func append(): Int64 {
    g12 += "x"
    return 1
}

main() {}

// ASSERT: scan global/static variable 'g2' is used before initialization during initializing 'g1'
// ASSERT: scan global/static variable 'g4' is used before initialization during initializing 'g3'
// ASSERT: scan global/static variable 'g6' is used before initialization during initializing 'g5'
// ASSERT: scan global/static variable 'g8' is used before initialization during initializing 'g7'
// ASSERT: scan global/static variable 'g12' is used before initialization during initializing 'g11'
// ASSERT: scan-not 'g10'
// ASSERT: scan 5 errors generated
