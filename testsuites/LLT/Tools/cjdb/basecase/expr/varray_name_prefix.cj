// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

class VArrayX {
    var v: Int64 = 7
}

main() {
    let obj = VArrayX()
    let items: VArray<Int64, $2> = [11, 12]
    println(obj.v + items[0])
}
