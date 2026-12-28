// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %cmp_opt %f -o %output %diag_json 2>&1 | compare %f
// EXEC: %compiler %local %cmp_opt %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args

class A {
    init(this) {}
    func f(this): Int64 { 42 }
    ~init(this) {}
}

main() {
    return A().f() - 42
}

// ASSERT: scan-3 "DiagKind": "parse_expected_name",
// ASSERT: scan-1 "DiagKind": "parse_finalizer_can_not_accept_any_parameter",
// ASSERT: scan "Errors": 4,
