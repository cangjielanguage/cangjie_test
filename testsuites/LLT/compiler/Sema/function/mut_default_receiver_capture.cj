// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %frontendCompiler %typecheck %diag_json %f 2>&1 | compare %f

struct S {
    var v: Int64 = 1
    mut func m(x!: Int64 = v): Int64 {
        let f = { => this.v }
        let g = { => v }
        f() + g()
    }
}

// ASSERT: scan-2 sema_capture_this_or_instance_field_in_func
// ASSERT: scan "Errors": 2
