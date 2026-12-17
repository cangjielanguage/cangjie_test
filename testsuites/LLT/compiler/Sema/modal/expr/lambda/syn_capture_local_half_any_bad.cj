// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// https://gitcode.com/Cangjie/cangjie_compiler/issues/1507
// A lambda capturing a @local? variable must not escape through Any.

// ERRCHECK: %compiler %local %f -Woff all %diag_json 2>&1

class F {
    let a = 1
    init() {}
    init(this @local?) { exclave { } }
}

func probeDirectLambdaAny(): Any {
    let v: F @ local? = F()
    let a: Any = { => v.a }
    a
}

main() {
    let a = probeDirectLambdaAny()
    if (let fn: () -> Int64 <- a) {
        fn()
    }
}

// ASSERT: scan-1 "DiagKind": "sema_mismatched_types",
// ASSERT: scan "Errors": 1,
