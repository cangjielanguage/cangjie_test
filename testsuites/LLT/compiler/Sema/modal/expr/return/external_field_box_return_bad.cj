// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// A non-Copyable struct read from a field of an external local value cannot be
// returned as an interface.

// EXEC-PIPE-1: %compiler %local %f -Woff all %diag_json 2>&1 | compare %f

interface I {}

struct G<T> <: I {
    let payload: T
    exclave init(this @local!, payload: T @local!) {
        this.payload = payload
    }
}

struct H<T> {
    let item: G<T>
    exclave init(this @local!, item: G<T> @local!) { this.item = item }
}

func withRegion<T>(x: H<T> @local!): I @local! {
    return x.item
}
func cleanup<T>(x: H<T> @local!): I @local! {
    try {
        return x.item
    } finally {}
}
func choose<T>(x: H<T> @local!, y: H<T> @local!, first: Bool): I @local? {
    if (first) { x.item } else { y.item }
}
func fromLoop<T>(x: H<T> @local!): I @local! {
    for (i in 0..3) {
        if (i == 1) { return x.item }
    }
    return x.item
}

main() {}

// ASSERT: scan-4 "DiagKind": "sema_internal_local_return",
// ASSERT: scan-1 "DiagKind": "sema_internal_local_half_return",
// ASSERT: scan "Errors": 5,
