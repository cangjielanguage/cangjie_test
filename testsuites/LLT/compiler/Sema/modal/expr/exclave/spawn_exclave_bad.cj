// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %local %f -Woff all %diag_json 2>&1

class C {
    init(this @local!) { exclave { println("born") } }
}
main(): Int64 {
    spawn {
        exclave { C() @local! }
        println("task running")
    }
    0
}

// ASSERT: scan "DiagKind": "sema_invalid_exclave",
// ASSERT: scan "Errors": 1,
