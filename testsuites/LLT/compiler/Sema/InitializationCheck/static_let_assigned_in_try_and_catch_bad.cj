// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %f -o %output %diag_json 2>&1 | compare %f

func compute(): Int64 {
    1
}

func risky(): Unit {
    throw Exception("boom")
}

class S {
    static let s: Int64
    static init() {
        try {
            s = compute()
            risky()
        } catch (e: Exception) {
            s = 2
        }
    }
}

main(): Int64 {
    println(S.s)
    0
}

// ASSERT: scan-1 "DiagKind": "sema_cannot_assign_to_immutable"
// ASSERT: scan-1 "Message": "cannot assign to immutable value"
// ASSERT: scan "Errors": 1
