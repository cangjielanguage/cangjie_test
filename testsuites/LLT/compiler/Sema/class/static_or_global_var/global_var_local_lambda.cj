// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %n.cj -o %output 2>&1 |compare %f

// Lambdas stored in local variables are followed.
class Box {
    let v = 42
}

let g1 = getFn()()
let g2 = Box()
let g3 = assignFn()()
let g4 = Box()
let g5 = beforeFn()()
let g6 = unusedFn()
let g7 = Box()
let g8 = getFnNoCall()
let g9 = Box()

func getFn(): () -> Int64 {
    let f = {=> g2.v}
    return f
}

func assignFn(): () -> Int64 {
    var f = {=> 0}
    f = {=> g4.v}
    return f
}

// `g2` is initialized before `g5`.
func beforeFn(): () -> Int64 {
    let f = {=> g2.v}
    return f
}

// A lambda assigned to a local variable is analyzed where the variable is referred,
// so this lambda is not analyzed and `g7` is not read by `g6`.
func unusedFn(): Int64 {
    var f = {=> 0}
    f = {=> g7.v}
    return 1
}

// A returned lambda is analyzed at the return even when the caller only stores it.
// This conservative choice avoids missing a lambda which is called later.
func getFnNoCall(): () -> Int64 {
    let f = {=> g9.v}
    return f
}

main() {}

// ASSERT: scan global/static variable 'g2' is used before initialization during initializing 'g1'
// ASSERT: scan global/static variable 'g4' is used before initialization during initializing 'g3'
// ASSERT: scan global/static variable 'g9' is used before initialization during initializing 'g8'
// ASSERT: scan-not initializing 'g5'
// ASSERT: scan-not 'g7'
// ASSERT: scan 3 errors generated
