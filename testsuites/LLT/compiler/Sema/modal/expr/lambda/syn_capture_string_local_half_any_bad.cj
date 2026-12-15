// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %local %f %diag_json 2>&1

func probeDirectLambdaAny(): Any {
    let s: String @ local! = "local_secret"
    let v: String @ local? = s
    let a: Any = { => println(v) }
    a
}

main() {
    let a = probeDirectLambdaAny()
    if (let fn: () -> Unit <- a) {
        fn()
    }
}

// ASSERT: scan-1 "DiagKind": "sema_mismatched_types",
// ASSERT: scan "Content": "expected 'Interface-Any', found '(() -> Unit) @local?'",
// ASSERT: scan "Errors": 1,
