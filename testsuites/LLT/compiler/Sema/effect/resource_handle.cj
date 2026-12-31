// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %enableEH %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan unexpected 'handle' in a try-with-resources expression
// ASSERT: scan resource_handle.cj:26:7:
// ASSERT: scan 1 error generated, 1 error printed.

import stdx.effect.Command

class Ask <: Command<Int64> {}
class Stop <: Command<Unit> {}

class R <: Resource {
    public func isClosed(): Bool { false }
    public func close(): Unit {}
}

main(): Unit {
    try (r = R()) {
        perform Ask()
    } catch (_: Exception) {
    } handle (_: Ask) {
        resume with 9
    } handle (_: Stop) {
        resume
    } finally {
    }
}
