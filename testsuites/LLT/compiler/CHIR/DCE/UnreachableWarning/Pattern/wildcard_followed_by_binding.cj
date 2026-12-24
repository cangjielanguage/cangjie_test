// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler %cmp_opt -O0 %diag_json %f -o %output > diagnostics0.log 2>&1
// EXEC: %cat diagnostics0.log | compare %f
// RUN-EXEC: %run %output
// EXEC: %compiler %cmp_opt -O2 %diag_json %f -o %output > diagnostics2.log 2>&1
// EXEC: %cat diagnostics2.log | compare %f
// RUN-EXEC: %run %output
// ASSERT: scan-2 "DiagKind": "sema_unreachable_pattern"

public enum E { A | B(Int64) | C }
public func integer(value: Int64): Int64 {
    match (value) {
        case 1 => 1
        case _ => 2
        case bound => bound
    }
}
public func payload(value: E): Int64 {
    match (value) {
        case B(1) => 1
        case _ => 2
        case B(bound) => bound
    }
}
main(): Int64 {
    if (integer(5) != 2 || integer(1) != 1 || payload(E.A) != 2 ||
        payload(E.B(1)) != 1 || payload(E.B(7)) != 2) { return 1 }
    return 0
}
