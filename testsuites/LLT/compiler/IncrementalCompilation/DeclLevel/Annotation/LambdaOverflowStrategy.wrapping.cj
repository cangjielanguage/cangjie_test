// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

main() {
    let increment = @OverflowWrapping { x: Int64 => x + 1 }
    let values = [Int64.Max]
    println(increment(values[0]))
}
