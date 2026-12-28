// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %enableEH %cmp_opt %f -o %output
// EXEC-PIPE-0: %run %set_stdx_path %output | compare %f
// ASSERT: scan-full true\n

import stdx.effect.Command

class Eff <: Command<Any> {}

main(): Unit {
    try {
        let value = perform Eff()
        println(value is Unit)
    } handle (_: Eff) {
        resume
    }
}
