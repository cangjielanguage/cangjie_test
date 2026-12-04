// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %cmp_opt -Woff unused %diag_json %n.cj 2>&1 | compare %f
// ASSERT: scan-1 "Severity": "error"
// ASSERT: scan-1 "DiagKind": "sema_cannot_assign_to_immutable"
// ASSERT: scan-1 "Message": "cannot assign to immutable value"
// ASSERT: scan-1 "Message": "variable 'a1' is immutable"

open class A {
    let a1: Int32
    public init() {
        a1 = 1
    }
}

class B <: A {
    public init() {
        a1 = 33
    }
}

main(): Int32 {
    return 0
}
