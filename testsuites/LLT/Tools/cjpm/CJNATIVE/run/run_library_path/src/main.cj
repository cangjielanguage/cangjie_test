// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package demo

import std.process.Process

main() {
    let paths = Process.current.getEnv("LD_LIBRARY_PATH") ?? ""
    if (!paths.isEmpty() && !paths.startsWith(":") && !paths.endsWith(":") && !paths.contains("::")) {
        println("library paths are nonempty")
    }
}
