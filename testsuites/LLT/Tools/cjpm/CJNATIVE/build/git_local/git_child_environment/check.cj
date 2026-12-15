// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package test

internal import std.env.*
internal import pro2.zoo.*

main() {
    if (z > 0 && (getVariable("GIT_DIR") ?? "") == "../git_child_environment" &&
        (getVariable("GIT_WORK_TREE") ?? "") == "." && (getVariable("GIT_TERMINAL_PROMPT") ?? "") == "1" &&
        (getVariable("GIT_SSH_COMMAND") ?? "") == "ssh") {
        println("caller environment preserved")
    }
}
