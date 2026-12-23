// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output

enum Value {
    | Pair(Int64, Int64)
    | Triple(Int64, Bool, Int64)
}

main(): Int64 {
    let sum = { x => match (x) {
        case Pair(a, b) => a + b
        case _ => 0
    } }
    let choose = { x => match (x) {
        case Triple(a, flag, b) => if (flag) { a } else { b }
        case _ => 0
    } }
    if (sum(Pair(1, 2)) == 3 && choose(Triple(4, false, 5)) == 5) {
        return 0
    }
    1
}
