// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %local %f -Woff all %diag_json 2>&1 | compare %f

class Box1 {
    let n: Int64
    exclave init(this @local!, n: Int64) { this.n = n }
}
class Holder {
    exclave init(this @local!) {}
    prop half: Box1 @local? {
        get() { exclave { Box1(42) } }
    }
    prop full: Box1 @local! {
        get() { exclave { Box1(42) } }
    }
}
func leakHalf(h: Holder @local!): Box1 @local? { h.half }
func leakFull(h: Holder @local!): Box1 @local! { h.full }
main() {}

// ASSERT: scan "DiagKind": "sema_internal_local_half_return",
// ASSERT: scan "DiagKind": "sema_internal_local_return",
// ASSERT: scan "DiagKind": "sema_external_local_arg",
// ASSERT: scan "Errors": 3,
