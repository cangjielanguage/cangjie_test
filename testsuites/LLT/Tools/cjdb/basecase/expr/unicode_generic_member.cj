// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

class 容器<T> {
    var opt: Option<T> = None

    func peek(): Option<T> {
        this.opt
    }

    func check() {
        println(this.opt.isNone())
    }
}

main() {
    let obj = 容器<Int64>()
    obj.check()
}
