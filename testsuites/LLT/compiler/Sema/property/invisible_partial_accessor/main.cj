// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: lib.cj
// EXEC: %compiler %cmp_opt %compile_lib_opt lib.cj -o lib.%middle
// EXEC: %frontendCompiler %typecheck %diag_json %f 2>&1 | compare %f

import lib.*

class B <: A {
    public mut prop p: Int64 { get() { 2 } }
    public static mut prop s: Int64 { get() { 2 } }
    public mut prop visible: Int64 { get() { 2 } }
}

// ASSERT: scan-2 sema_property_must_have_accessors
// ASSERT: scan "Errors": 2
