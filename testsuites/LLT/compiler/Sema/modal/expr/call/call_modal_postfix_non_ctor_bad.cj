// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %local %f -Woff all %diag_json 2>&1

class C {
    init() {}
    init(this @local!) { exclave { } }
    func foo(this @local!) {}
}

type Num = Int64

func bar(): Int64 { 1 }

main() {
    let f = bar
    (bar()@local!).missing()
    (f()@local!).missing()
    (Num(1)@local!).missing()
    let b = C()@local!.foo()@local!
}

// ASSERT: scan-4 "DiagKind": "sema_mode_on_non_constructor_call",
// ASSERT: scan "Errors": 4,
