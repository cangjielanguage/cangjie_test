// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package cacheddeps
interface M { static func make(): Int64 }
func read<T>(): Int64 where T <: M { T.make() }
func bridge<T>(): Int64 { ordinaryHelper() }
var first = read<First>()
var second = read<Second>()
var repeated = read<First>()
var ordinary = bridge<Int64>()
main(): Int64 {
    if (first != 42 || second != 40 || repeated != 42 || ordinary != 41) { return 1 }
    return 0
}
