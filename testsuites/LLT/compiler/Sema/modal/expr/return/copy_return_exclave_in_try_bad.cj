// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %local %f -Woff all %diag_json 2>&1 | compare %f

interface I {}
struct C <: Copyable & I {}
class R <: Resource {
    public func isClosed(): Bool { false }
    public func close(): Unit {}
}
func inTry(): I @local! {
    try { exclave { C() } } finally {}
}
func inCatch(): I @local! {
    try { throw Exception("catch") } catch (_: Exception) { exclave { C() } }
}
func inLoop(): ?I @local! {
    for (_ in 0..1) {
        try { exclave { C() } } finally {}
    }
    exclave { None }
}
func inResource(): I @local! {
    try (resource = R()) { exclave { C() } }
    exclave { C() }
}
main() {}

// ASSERT: scan-4 "DiagKind": "sema_invalid_exclave",
// ASSERT: scan "Errors": 4,
