// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %frontendCompiler %typecheck %error_count_limit_all %diag_json %f 2>&1 | compare %f

type Pair = (Int64, Bool)
type Callback = (Int64) -> Bool

interface Writable {
    mut prop value: Int64 {
        get() { 0 }
        set(_) {}
    }
}

extend Pair <: Writable {}
extend Callback <: Writable {}

extend Pair {
    public mut prop extra: Int64 {
        get() { 0 }
        set(_) {}
    }
}

extend Callback {
    public mut prop extra: Int64 {
        get() { 0 }
        set(_) {}
    }
}

// ASSERT: scan-4 "DiagKind": "sema_illegal_extended_type"
// ASSERT: scan-2 "DiagKind": "sema_interface_is_not_extendable"
// ASSERT: scan-2 "DiagKind": "sema_immutable_type_illegal_property"
// ASSERT: scan "Errors": 8
