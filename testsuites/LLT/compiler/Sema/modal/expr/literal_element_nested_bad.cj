// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %local %f -Woff all %diag_json 2>&1

class C { init(this @local!) { exclave {} } }

func takeArray(value: Array<C> @local!) {}
func takeTuple(value: (Array<C>, Int64) @local!) {}
func takeNestedArray(value: Array<Array<C>> @local!) {}

func ifBranch(flag: Bool, x: C @local!) {
    takeArray(if (flag) { [x] } else { [C() @local!] })
}

func matchBranch(flag: Bool, x: C @local!) {
    takeArray(match (flag) { case true => [x]; case false => [C() @local!] })
}

func tryBranch(x: C @local!) {
    takeArray(try { [x] } catch (_: Exception) { [C() @local!] })
}

func nestedTuple(x: C @local!) { takeTuple(([x], 0)) }
func nestedArray(x: C @local!) { takeNestedArray([[x]]) }

main() {}

// ASSERT: scan-5 "DiagKind": "sema_mismatched_types",
// ASSERT: scan "Errors": 5,
