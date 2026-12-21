// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %frontendCompiler %typecheck %diag_json %f 2>&1 | compare %f

open class A {
    public open mut prop p: Int64 {
        get() { 1 }
        set(_) {}
    }
}
class B <: A {
    public mut prop q: Int64 { get() { 2 } }
}

// ASSERT: scan sema_property_must_have_accessors
// ASSERT: scan "Errors": 1
