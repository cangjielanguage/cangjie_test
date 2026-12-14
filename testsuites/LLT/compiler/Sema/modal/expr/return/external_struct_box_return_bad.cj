// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %local %f -Woff all %diag_json 2>&1 | compare %f

interface I {}
struct S <: I {}
struct G<T> <: I {
    let value: T
    init(value: T) { this.value = value }
}

func implicit(value: S @local!): I @local! { value }
func explicit(value: S @local!): I @local! { return value }
func generic<T>(value: G<T> @local!): I @local! { value }
func cleanup(value: S @local!): I @local! {
    try { return value } finally {}
}

main() {}

// ASSERT: scan-4 "DiagKind": "sema_internal_local_return",
// ASSERT: scan "Errors": 4,
