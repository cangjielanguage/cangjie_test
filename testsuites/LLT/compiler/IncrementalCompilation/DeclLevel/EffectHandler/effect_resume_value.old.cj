// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.


import stdx.effect.Command
class Eff <: Command<Int64> {}
func helper(): Int64 {
    try { perform Eff() } handle (_: Eff) { resume with 10 }
}
main() {
    println("val=${helper()}")
}

// ASSERT: scan val=10
