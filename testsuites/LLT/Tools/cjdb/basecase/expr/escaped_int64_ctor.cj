// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

class `Int64` {
    var v: Int64
    public init(n: Int64) { this.v = n }
}
main() {
    let a = `Int64`(7)
    println(a.v)
}
