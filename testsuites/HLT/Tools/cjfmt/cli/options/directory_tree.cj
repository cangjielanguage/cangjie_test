/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

import std.convert.Parsable
import std.fs.*

main(args: Array<String>) {
    let dir = args[0] + "/d" * Int64.parse(args[1])
    Directory.create(dir, recursive: true)
    File.writeTo(dir + "/deep.cj", File.readFrom(args[2]))
}
