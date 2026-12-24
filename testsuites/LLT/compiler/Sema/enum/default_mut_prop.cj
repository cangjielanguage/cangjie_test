// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %frontendCompiler %typecheck %diag_json %f 2>&1 | compare %f

var stored = 0

interface ReadOnly {
    prop value: Int64 {
        get() { stored }
    }
}

interface Writable {
    mut prop value: Int64 {
        get() { stored }
        set(v) { stored = v }
    }
}

enum Reader <: ReadOnly { A }
enum Writer <: Writable { B }

// ASSERT: scan-1 sema_interface_is_not_extendable
// ASSERT: scan interface 'Writable' contains mutable member 'value'
// ASSERT: scan "Errors": 1
