// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package genericinit
interface Makeable {
    static func make(): Int64
}
class FieldInit<T> where T <: Makeable {
    var value = T.make()
}
class ExplicitInit<T> where T <: Makeable {
    var value: Int64
    init() { value = T.make() }
}
var fieldObject = FieldInit<Int64>()
var explicitObject = ExplicitInit<Int64>()
var customObject = FieldInit<CustomMaker>()
main(): Int64 {
    if (fieldObject.value != 40 || explicitObject.value != 40) { return 1 }
    if (customObject.value != 42) { return 2 }
    return 0
}
