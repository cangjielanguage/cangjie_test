// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %n.cj -o %output 2>&1 |compare %f

// Function values read as arguments are analyzed conservatively.
class Box {
    public var v: Int64 = 42
}

class Holder {
    public var f: () -> Int64 = { => 0 }
}

let h = Holder()
let g1 = runMember()
var g2 = Box()

func applyMember(fn: () -> Int64): Int64 {
    fn()
}

func setupMember() {
    h.f = { => g2.v }
}

func runMember(): Int64 {
    setupMember()
    return applyMember(h.f)
}

var cb: () -> Int64 = { => 0 }
let g3 = runGlobal()
var g4 = Box()

func applyGlobal(fn: () -> Int64): Int64 {
    fn()
}

func setupGlobal() {
    cb = { => g4.v }
}

func runGlobal(): Int64 {
    setupGlobal()
    return applyGlobal(cb)
}

main() {}

// ASSERT: scan global/static variable 'g2' is used before initialization during initializing 'g1'
// ASSERT: scan global/static variable 'g4' is used before initialization during initializing 'g3'
// ASSERT: scan 2 errors generated
