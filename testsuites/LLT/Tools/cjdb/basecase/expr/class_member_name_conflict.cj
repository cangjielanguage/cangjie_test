// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Box intentionally shares its name with std.core.Box.
class Box {
    var opt: Option<Int64> = None
    var v: Int64 = 42

    func peek(): Option<Int64> {
        this.opt
    }

    func check() {
        println(this.v)
    }
}

main() {
    let box = Box()
    box.check()
}
