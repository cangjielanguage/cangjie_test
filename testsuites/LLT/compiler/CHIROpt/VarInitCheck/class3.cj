// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %cmp_opt -Woff unused %diag_json %n.cj 2>&1 | compare %f
// ASSERT: scan-1 "Severity": "error"
// ASSERT: scan-1 "DiagKind": "sema_class_uninitialized_field"
// ASSERT: scan-1 "Message": "the uninitialized member variable 'a1' is not initialized in the constructor of class or struct"

open class A {
    let a1: Int32
    public init() {}
}

class B <: A {
    public init() {
        a1 = 33
    }
}

main() {
    0
}
