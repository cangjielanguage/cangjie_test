// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %local %f -Woff all %diag_json 2>&1

interface I {}

class C <: I {
    var item: I

    exclave init(this @local!, item: I @local!) {
        this.item = item
    }

    func invalid(this @local!) {
        var local: I @local! = Seed()
        local = this
        let holder: C @local! = C(Seed())
        holder.item = this
        let alias: I @local! = this
    }
}

class Seed <: I {
    exclave init(this @local!) {}
}

main() {}

// ASSERT: scan-3 "DiagKind": "sema_bad_local_assignment",
// ASSERT: scan "Errors": 3,
