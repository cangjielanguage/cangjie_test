// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %local %f -Woff all %diag_json 2>&1

// A dynamic call on an Extern value cannot select a constructor mode.
func test<T>(h: Extern<T>): Unit where T <: ForeignRuntime<T> {
    h(1) @local!
    h(1) @local?
    h(1) @~local
    h.foo(1) @local!
    h[0](1) @local!
    h(1)(2) @local!
}

main() {}

// ASSERT: scan-6 "DiagKind": "sema_mode_on_non_constructor_call",
// ASSERT: scan "Errors": 6,

// Check the primary location of each diagnostic at the first character after '@'.
// ASSERT: regex "Location":[^}]*"Line": 11,\s*"Column": 11\b
// ASSERT: regex "Location":[^}]*"Line": 12,\s*"Column": 11\b
// ASSERT: regex "Location":[^}]*"Line": 13,\s*"Column": 11\b
// ASSERT: regex "Location":[^}]*"Line": 14,\s*"Column": 15\b
// ASSERT: regex "Location":[^}]*"Line": 15,\s*"Column": 14\b
// ASSERT: regex "Location":[^}]*"Line": 16,\s*"Column": 14\b
