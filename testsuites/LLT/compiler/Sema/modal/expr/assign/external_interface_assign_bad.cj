// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %local %f -Woff all %diag_json 2>&1

interface I {}
struct S <: I {
    let number: Int64
    exclave init(this @ local!, number: Int64) { this.number = number }
}

class Holder {
    var item: I
    var items: VArray<S, $1>

    exclave init(this @ local!, value: I @ local!) {
        item = value
        items = [S(0)]
    }

    func setItem(this @ local!, value: S @ local!) {
        item = value
    }
}

func update(holder: Holder @ local!, value: S @ local!) {
    holder.item = value
    let local: S @ local! = S(1)
    holder.items[0] = local
}

func initialize(value: S @ local!) {
    let item: I @ local! = value
}

main() {}

// ASSERT: scan-4 "DiagKind": "sema_bad_local_assignment",
// ASSERT: scan "Errors": 4,
