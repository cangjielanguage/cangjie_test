// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %enableEH %cmp_opt %f -o %output
// EXEC-PIPE-0: %run %set_stdx_path %output | compare %f
// ASSERT: scan-full first:9 close-second close-first caught finally stop close-last done\n

import stdx.effect.Command

class Ask <: Command<Int64> {}

class R <: Resource {
    public R(let name: String) {}
    public func isClosed(): Bool { false }
    public func close(): Unit { print("close-${name} ") }
}

main(): Unit {
    try (a = R("first"), b = R("second")) {
        let n = perform Ask()
        print("${a.name}:${n} ")
        throw Exception()
    } catch (_: Exception) {
        print("caught ")
    } handle (_: Ask) {
        resume with 9
    } finally {
        print("finally ")
    }

    try (r = R("last")) {
        perform Ask()
        print("unexpected ")
    } handle (_: Ask) {
        print("stop ")
    }
    println("done")
}
