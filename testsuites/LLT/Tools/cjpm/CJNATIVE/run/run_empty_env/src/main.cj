// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package demo

import std.process.Process

main() {
    let before = Process.current.getEnv("CJPM_BEFORE") ?? ""
    let after = Process.current.getEnv("CJPM_AFTER") ?? ""
    println("before=[${before}]")
    println("after=[${after}]")
}
