// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %frontendCompiler %typecheck %diag_json %f 2>&1 | compare %f

interface Mutable {
    mut prop value: Int64 {
        get() { 0 }
        set(_) {}
    }
}

type Alias = Mutable
enum E { | C }
extend Int64 <: Alias {}
extend E <: Alias {}

// ASSERT: scan-2 sema_interface_is_not_extendable
// ASSERT: scan "Errors": 2
