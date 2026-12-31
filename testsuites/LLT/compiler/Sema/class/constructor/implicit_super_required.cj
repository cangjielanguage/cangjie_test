// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %frontendCompiler %typecheck %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan there is no non-parameter constructor in super class, please invoke super call explicitly

open class Base {
    private init() {}
    public init(x: Int64, y!: Int64 = 1) {}
}

class Derived <: Base {
    public init() {}
}
