// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %local %f -Woff all %diag_json 2>&1

class C {
    init() {}
    exclave init(this @local!) {}
}
func take(value: C @local!) {}
func test(value: ?C @local!, fallback: C @local!) { take(value ?? fallback) }
func testFallback(fallback: C @local!) {
    let value: ?C @local! = C() @local!
    take(value ?? fallback)
}
func testHeapFallback() {
    let value: ?C @local! = C() @local!
    let fallback = C()
    let result = value ?? fallback
    take(result)
}
main() {}

// ASSERT: scan-3 "DiagKind": "sema_mismatched_types",
// ASSERT: scan "Errors": 3,
