// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %frontendCompiler %typecheck %diag_json %f 2>&1 | compare %f

interface Required {
    mut prop value: Int64
}

interface Provided {
    mut prop value: Int64 {
        get() { 0 }
        set(_) {}
    }
}

type Alias = Provided
interface Derived <: Alias {}
enum Direct <: Required { A }
enum Indirect <: Derived { B }

enum Extended { D }
extend Extended {
    public mut prop value: Int64 {
        get() { 0 }
        set(_) {}
    }
}

// ASSERT: scan-2 sema_interface_is_not_extendable
// ASSERT: scan-1 sema_immutable_type_illegal_property
// ASSERT: scan "Errors": 3
