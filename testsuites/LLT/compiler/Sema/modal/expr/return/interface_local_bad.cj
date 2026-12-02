// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %local %f -Woff all %diag_json 2>&1

interface I {}

struct S <: I {
    let text: String
    exclave init(this @local!, text: String @local!) { this.text = text }
}

func maybe(): I @local? {
    let value = S("local") @local!
    value
}

main() {}

// ASSERT: scan-1 "DiagKind": "sema_internal_local_half_return",
// ASSERT: scan "Errors": 1,
