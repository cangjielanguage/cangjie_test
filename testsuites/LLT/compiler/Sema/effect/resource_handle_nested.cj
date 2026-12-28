// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %enableEH %cmp_opt %f -o %output
// EXEC-PIPE-0: %run %set_stdx_path %output | compare %f
// ASSERT: scan-full 9 closed finally\n

import stdx.effect.Command

class Ask <: Command<Int64> {}

class R <: Resource {
    public func isClosed(): Bool { false }
    public func close(): Unit { print("closed ") }
}

main(): Unit {
    try {
        try (r = R()) {
            let n = perform Ask()
            print("${n} ")
        }
    } handle (_: Ask) {
        resume with 9
    } finally {
        println("finally")
    }
}
