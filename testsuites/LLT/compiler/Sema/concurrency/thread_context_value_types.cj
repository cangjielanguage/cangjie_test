// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %frontendCompiler %typecheck %diag_json %f 2>&1 | compare %f

import std.core

type TC = core.ThreadContext
type Wrapped = (TC)

struct DirectStruct <: ThreadContext {
    public func end(): Unit {}
    public func hasEnded(): Bool { false }
}

enum DirectEnum <: core.ThreadContext {
    A
    public func end(): Unit {}
    public func hasEnded(): Bool { false }
}

struct AliasedStruct <: TC {
    public func end(): Unit {}
    public func hasEnded(): Bool { false }
}

enum AliasedEnum <: Wrapped {
    A
    public func end(): Unit {}
    public func hasEnded(): Bool { false }
}

// ASSERT: scan-4 sema_inherit_thread_context_invalid
// ASSERT: scan "Errors": 4
