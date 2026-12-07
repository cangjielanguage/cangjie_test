// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %local %f -Woff all %diag_json 2>&1

class D {
    init(this @local!) { exclave {} }
}

class C {
    let child: D
    init(this @local!) { exclave { child = D() @local! } }
}

func externalChain(value: ?C @local!) {
    let child: ?D @local! = value?.child
}

main() {}

// ASSERT: scan "DiagKind": "sema_mismatched_types",
// ASSERT: scan "Errors": 1,
