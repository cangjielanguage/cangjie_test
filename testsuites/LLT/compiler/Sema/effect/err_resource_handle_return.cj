// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %enableEH %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan err_resource_handle_return.cj:23:5:
// ASSERT: scan-not :0:0:

import stdx.effect.Command

class Ask <: Command<Int64> {}

class R <: Resource {
    public func isClosed(): Bool { false }
    public func close(): Unit {}
}

func f(): Int64 {
    try (r = R()) {
        return 1
    } handle (_: Ask) {
        resume with 1
    }
    return 2
}

main() {}
