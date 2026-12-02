// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %local %f -Woff all %diag_json 2>&1

func ifBranch(c: Bool, a: String @local!) {
    let x: String @local! = if (c) { a } else { "x" }
}

func matchBranch(n: Int64, a: String @local!) {
    let x: String @local! = match (n) {
        case 0 => "x"
        case _ => a
    }
}

func tryBranch(a: String @local!) {
    let x: String @local! = try { "x" } catch (_: Exception) { a }
}

class C {
    init() {}
    init(this @local!) { exclave {} }
}

func coalescingLeftBranch(value: ?C @local!) {
    let x: C @local! = value ?? C()
}

func coalescingRightBranch(value: C @local!) {
    let none: ?C @local! = None
    let x: C @local! = none ?? value
}

main() {}

// ASSERT: scan-5 "DiagKind": "sema_mismatched_types",
// ASSERT: scan "Errors": 5,
