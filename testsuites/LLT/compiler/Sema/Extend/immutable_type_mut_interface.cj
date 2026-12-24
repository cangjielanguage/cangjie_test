// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %frontendCompiler %typecheck %error_count_limit_all %diag_json %f 2>&1 | compare %f

enum E { A }

interface Writable {
    mut prop value: Int64 {
        get() { 0 }
        set(_) {}
    }
}

extend Int8 <: Writable {}
extend Int16 <: Writable {}
extend Int32 <: Writable {}
extend Int64 <: Writable {}
extend IntNative <: Writable {}
extend UInt8 <: Writable {}
extend UInt16 <: Writable {}
extend UInt32 <: Writable {}
extend UInt64 <: Writable {}
extend UIntNative <: Writable {}
extend Float16 <: Writable {}
extend Float32 <: Writable {}
extend Float64 <: Writable {}
extend Bool <: Writable {}
extend Unit <: Writable {}
extend Nothing <: Writable {}
extend Rune <: Writable {}
extend String <: Writable {}
extend<T> Range<T> <: Writable {}
extend E <: Writable {}

// ASSERT: scan-20 "DiagKind": "sema_interface_is_not_extendable"
// ASSERT: scan "Errors": 20
