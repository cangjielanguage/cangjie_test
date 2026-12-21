// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %diag_json %f -o %output

import std.core

type TC = ThreadContext

class A <: core.ThreadContext {
    public func end(): Unit {}
    public func hasEnded(): Bool {
        false
    }
}

class B <: TC {
    public func end(): Unit {}
    public func hasEnded(): Bool {
        false
    }
}

main() {}

// ASSERT: scan-2 sema_inherit_thread_context_invalid
// ASSERT: scan "Errors": 2
