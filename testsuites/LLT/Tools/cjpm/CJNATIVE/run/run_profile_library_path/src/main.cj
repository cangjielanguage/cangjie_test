// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package demo

import std.process.Process

@When[os == "macOS"]
let libraryPath = "DYLD_FALLBACK_LIBRARY_PATH"
@When[os != "macOS"]
let libraryPath = "LD_LIBRARY_PATH"

main() {
    let paths = Process.current.getEnv(libraryPath) ?? ""
    if (paths.contains("cjpm_marker") && !paths.startsWith(":") && !paths.endsWith(":") && !paths.contains("::")) {
        println("library path normalized")
    }
}
