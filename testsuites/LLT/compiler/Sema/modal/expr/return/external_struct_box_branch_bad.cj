// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// A non-Copyable struct value of an external `@local!` parameter returned as an
// interface through a branch (nested if, try/finally, match) is rejected.

// EXEC-PIPE-1: %compiler %local %f -Woff all %diag_json 2>&1 | compare %f

interface I {}
struct S <: I {}

// Rejected: 1 error each.
func nestedIf(value: S @local!, first: Bool): I @local? {
    if (first) {
        if (first) { value } else { value }
    } else { value }
}
func finallyValue(value: S @local!, first: Bool): I @local? {
    try {
        if (first) { value } else { value }
    } finally {}
}
func matchValue(value: S @local!, n: Int64): I @local? {
    match (n) {
        case 0 => value
        case _ => value
    }
}

main() {}

// ASSERT: scan-3 "DiagKind": "sema_internal_local_half_return",
// ASSERT: scan "Errors": 3,
