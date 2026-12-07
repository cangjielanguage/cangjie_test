// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %local %f -Woff all %diag_json 2>&1

struct P {
    var value: Int64 = 0
    init(this @local!) { exclave {} }
}

func takeTuple(value: (P, P) @local!) {}
func takeArray(value: Array<P> @local!) {}
func takeVArray(value: VArray<P, $1> @local!) {}

func external(value: P @local!) {
    takeTuple((value, value))
    takeArray([value])
    takeVArray([value])
}

main() {}

// ASSERT: scan-3 "DiagKind": "sema_mismatched_types",
// ASSERT: scan "Errors": 3,
