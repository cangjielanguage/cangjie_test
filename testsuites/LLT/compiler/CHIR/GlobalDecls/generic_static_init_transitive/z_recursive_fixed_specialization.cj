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
struct First <: M {
    public static func make(): Int64 { 7 }
}
func read<T>(stop: Bool): Int64 where T <: M {
    if (stop) { T.make() } else { read<Int64>(true) }
}
var result = read<First>(false)
main(): Int64 { if (result == 40) { 0 } else { 1 } }
