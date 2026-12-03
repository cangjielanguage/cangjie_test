// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %cmp_opt -Woff unused %diag_json %n.cj 2>&1 | compare %f
// ASSERT: scan-3 "Severity": "error"
// ASSERT: scan-3 "DiagKind": "sema_cannot_assign_to_immutable"
// ASSERT: scan-3 "Message": "cannot assign to immutable value"
// ASSERT: scan-3 "Message": "variable 'a' is immutable"

public func foo1() {
    while (true) {
        let a: Int32
        try {
            a = 1
        } finally {
        }
    }
}

public func foo2() {
    while (true) {
        let a: Int32
        try {
            a = 1
        } catch(_) {
            a = 2
        } finally {
        }
    }
}

public func foo3() {
    let a: Int32
    try {
        while (true) {
            a = 1
        }
    } finally {
        a = 2
    }
}

public func foo4() {
    try {
        let a: Int32
        while (true) {
            a = 1
        }
    } finally {
    }
}

main() : Int32 {
    return 0
}

// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.
