// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

internal import std.time.*

main() {
    let east = TimeZone("East", Duration.hour * 8)
    let first = DateTime.of(year: -999999999, month: 1, dayOfMonth: 1, hour: 8, timeZone: east)
    let before = first - Duration.second
    let negative = DateTime.ofUTC(year: -1, month: 1, dayOfMonth: 2)
    println(negative.year)
}
