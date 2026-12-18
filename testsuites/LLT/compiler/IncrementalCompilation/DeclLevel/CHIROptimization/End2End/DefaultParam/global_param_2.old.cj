// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

func f(x!: Int64 = 1): Int64 {
    match (x) {
        case 1 => 0
        case 2 => 1
        case 3 => 2
        case 4 => 3
        case 5 => 4
        case 6 => 5
        case _ => -1
    }
}
