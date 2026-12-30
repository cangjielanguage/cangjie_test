// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

internal import std.time.*

main() {
    let west = TimeZone("West", Duration.hour * (-5))
    let last = DateTime.of(year: 999999999, month: 12, dayOfMonth: 31, hour: 18,
        minute: 59, second: 59, timeZone: west)
    let after = last + Duration.second
    let padded = DateTime.ofUTC(year: 7, month: 2, dayOfMonth: 3, hour: 4, minute: 5, second: 6)
    println(padded.year)
}
