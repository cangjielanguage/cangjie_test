// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %n.cj -o %output 2>&1 |compare %f

// A member lambda assigned to a local variable and then called is analyzed.
class Box {
    public var v: Int64 = 42
}

class Holder {
    public var f: () -> Int64 = { => 0 }
}

let h = Holder()
let g1 = run()
var g2 = Box()

func setup() {
    h.f = { => g2.v }
}

func run(): Int64 {
    setup()
    let cb = h.f
    return cb()
}

main() {}

// ASSERT: scan global/static variable 'g2' is used before initialization during initializing 'g1'
// ASSERT: scan 1 error generated
