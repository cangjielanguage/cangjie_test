// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

import std.process.*
import helper.*

main(): Int64 {
    let paths = Process.current.getEnv("LD_LIBRARY_PATH") ?? ""
    if (paths.isEmpty() || paths.startsWith(":") || paths.endsWith(":") || paths.contains("::")) {
        return 1
    }
    println(message())
    return 0
}
