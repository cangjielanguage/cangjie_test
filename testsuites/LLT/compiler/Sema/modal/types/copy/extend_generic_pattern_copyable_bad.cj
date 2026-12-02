// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %local %f -Woff all %diag_json 2>&1

struct S<T, U> {
    init() {}
}

extend<A, B> S<?B, A> <: Copyable {}

main() {
    let nonmatching: S<String, Int64> @local? = S<String, Int64>()
    let rejected: S<String, Int64> @local! = nonmatching
}

// ASSERT: scan "DiagKind": "sema_mismatched_types",
// ASSERT: scan "Line": 17,
// ASSERT: scan "Errors": 1,
