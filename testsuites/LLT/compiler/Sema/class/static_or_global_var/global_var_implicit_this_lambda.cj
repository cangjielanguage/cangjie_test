// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %n.cj -o %output 2>&1 |compare %f

// A member lambda called through implicit this is analyzed.
class Box {
    public var v: Int64 = 42
}

let g1 = H().run()
let g2 = Box()

class H {
    public var cb: () -> Int64 = { => 0 }

    public func run(): Int64 {
        cb = { => g2.v }
        cb()
    }
}

main() {}

// ASSERT: scan global/static variable 'g2' is used before initialization during initializing 'g1'
// ASSERT: scan 1 error generated
