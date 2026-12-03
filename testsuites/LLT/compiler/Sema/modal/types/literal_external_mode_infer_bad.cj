// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %local %diag_json -Woff all %f 2>&1 | compare %f

func tupleExternal(x: String @local!) {
    let tuple = (x, (("Hello")))
    let full: (String, String) @local! = tuple
    let heap: (String, String) = tuple
}

func tupleInterpolated(x: String @local!) {
    let tuple = (x, (("${x}42")))
    let full: (String, String) @local! = tuple
    let heap: (String, String) = tuple
}

func arrayExternal(x: String @local!) {
    let array = [x, (("Hello"))]
    let full: Array<String> @local! = array
    let heap: Array<String> = array
}

func arrayHeapElement(x: String @local!, heap: String) {
    let array = [x, heap]
    let full: Array<String> @local! = array
}

main() {}

// ASSERT: scan-7 "DiagKind": "sema_mismatched_types",
// ASSERT: scan "Errors": 7,
