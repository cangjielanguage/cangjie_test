// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %frontendCompiler %typecheck %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan ambiguous match for function call 'super'

open class Base {
    private init() {}
    public init(x!: Int64 = 1) {}
    public init(y!: Bool = true) {}
}

class Derived <: Base {
    public init() {}
}
