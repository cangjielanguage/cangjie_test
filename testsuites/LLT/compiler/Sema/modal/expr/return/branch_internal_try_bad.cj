// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// A non-copy value of internal @local! type is still rejected when a branch of a 'try' expression returns it; only
// copy-typed results are exempt.

// ERRCHECK: %compiler %local %f -Woff all %diag_json 2>&1

struct T <: ToString {
    let v: Int64 = 0
    init() {}
    exclave init(this @local!) {}
    public func toString(): String { "t" }
}

func tryInternalBranch(c: Bool): ToString @local! {
    let a = T() @local!
    try { if (c) { throw Exception("e") }; a } catch (_: Exception) { "6" }
}

func tryReturnInternal(c: Bool): ToString @local! {
    let a = T() @local!
    try { if (c) { throw Exception("e") }; return "5" } catch (_: Exception) { return a }
}

main() {}

// ASSERT: scan-3 "DiagKind": "sema_internal_local_return",
// ASSERT: scan "Errors": 3,
