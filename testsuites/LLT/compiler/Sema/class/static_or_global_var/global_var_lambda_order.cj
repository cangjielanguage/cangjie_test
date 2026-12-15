// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %n.cj -o %output 2>&1 |compare %f

// Assigned lambdas are pre-registered, so analysis does not depend on traversal order.
class Box {
    public var v: Int64 = 42
}

let loopUse = loopFn()()
let loopBox = Box()

func loopFn(): () -> Int64 {
    var f = { => 0 }
    var i = 0
    while (i < 2) {
        if (i == 1) {
            return f
        }
        f = { => loopBox.v }
        i++
    }
    return { => 0 }
}

class Holder {
    public var cb: () -> Int64 = { => 0 }
}

let holder = Holder()
let memberUse = runMember()
let memberBox = Box()

func runMember(): Int64 {
    setupCb()
    holder.cb()
}

func setupCb(): Unit {
    holder.cb = { => memberBox.v }
}

main() {}

// ASSERT: scan global/static variable 'loopBox' is used before initialization during initializing 'loopUse'
// ASSERT: scan global/static variable 'memberBox' is used before initialization during initializing 'memberUse'
// ASSERT: scan 2 errors generated
