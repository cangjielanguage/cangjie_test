// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %f -o %output %diag_json 2>&1 | compare %f

func compute(): Int64 {
    1
}

class FinallyBox {
    static let s: Int64
    static init() {
        try {
            s = compute()
        } catch (e: Exception) {
        } finally {
            s = 2
        }
    }
}

class AfterTryBox {
    static let s: Int64
    static init() {
        try {
            s = compute()
        } catch (e: Exception) {
        }
        s = 2
    }
}

class RecoveringCatch {
    static let s: Int64
    static init() {
        try {
            if (compute() == 1) {
                s = 1
                throw Exception("fail")
            }
        } catch (e: Exception) {
        }
        s = 2
    }
}

class InnerRecovery {
    static let s: Int64
    static init() {
        try {
            try {
                if (compute() == 1) {
                    s = 1
                    throw Exception("fail")
                }
            } catch (inner: Exception) {}
        } catch (outer: Exception) { throw outer }
        s = 2
    }
}

class OuterRecovery {
    static let s: Int64
    static init() {
        try {
            try {
                if (compute() == 1) {
                    s = 1
                    throw Exception("fail")
                }
            } catch (inner: Exception) { throw inner }
        } catch (outer: Exception) {}
        s = 2
    }
}

class OuterFinally {
    static let s: Int64
    static init() {
        try {
            try {
                if (compute() == 1) {
                    s = 1
                    throw Exception("fail")
                }
            } catch (inner: Exception) { throw inner }
        } finally { s = 2 }
    }
}

main(): Int64 {
    println(FinallyBox.s + AfterTryBox.s)
    0
}

// ASSERT: scan-6 "DiagKind": "sema_cannot_assign_to_immutable"
// ASSERT: scan-6 "Message": "cannot assign to immutable value"
// ASSERT: scan "Errors": 6
