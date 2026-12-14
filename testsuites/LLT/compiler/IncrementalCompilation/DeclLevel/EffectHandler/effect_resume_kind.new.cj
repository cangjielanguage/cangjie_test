// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.


import stdx.effect.Command
class Eff <: Command<Exception> {}
func helper(): Exception {
    try { perform Eff() } handle (_: Eff) { resume throwing Exception("same") }
}
main() {
    try { println("value=${helper().message}") } catch (e: Exception) { println("throw=${e.message}") }
}

// ASSERT: scan throw=same
