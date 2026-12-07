// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %local %f -Woff all %diag_json 2>&1

class C {}
struct S<T> {
    var value: T
    init(value: T) { this.value = value }
}
struct A <: Copyable {}
extend S<A> <: Copyable {}
main() {
    let value: S<C> @local? = S<C>(C())
    let copy: S<C> @local! = value
}

// ASSERT: scan "DiagKind": "sema_mismatched_types",
// ASSERT: scan "Errors": 1,
