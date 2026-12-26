// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

class 计数器 {
    var 数值: Int64 = 42

    func 检查() {
        println(this.数值)
    }
}

main() {
    let obj = 计数器()
    obj.检查()
}
