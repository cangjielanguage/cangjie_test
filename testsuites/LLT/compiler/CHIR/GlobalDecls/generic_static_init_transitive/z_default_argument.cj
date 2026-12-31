// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: bb.cj
// EXEC: %compiler %cmp_opt -O0 %f bb.cj -o %output
// EXEC: %run %output
// EXEC: %compiler %cmp_opt -O0 bb.cj %f -o %output
// EXEC: %run %output
// EXEC: %compiler %cmp_opt -O2 %f bb.cj -o %output
// EXEC: %run %output
// EXEC: %compiler %cmp_opt -O2 bb.cj %f -o %output
// EXEC: %run %output

package transitiveinit
interface M { static func make(): Int64 }
class D<T> where T <: M {
    let value: Int64
    init(a!: Int64 = T.make()) { value = a }
}
var explicit = D<Int64>(a: 7).value
var result = D<Int64>().value
main(): Int64 { if (explicit == 7 && result == 40) { 0 } else { 1 } }
