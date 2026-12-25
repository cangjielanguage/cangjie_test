// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %diag_json -Woff all %f 2>&1 | compare %f

interface I1 { const func f(): Int64 { 1 } }
interface I2 { func f(): Int64 { 2 } }
interface I3 { const func f(): Int64 { 3 } }
interface Requirement { const func f(): Int64 }

class C <: I1 & I2 {
    public const init() {}
    public func f(): Int64 { 4 }
}

struct S <: I3 & I2 {
    public func f(): Int64 { 5 }
}

class Missing <: I1 & I2 {}
class MissingWithRequirement <: I1 & I2 & Requirement {}

const func callF<T>(t: T): Int64 where T <: I1 { t.f() }
const result = callF<C>(C())

main() {}

// ASSERT: scan-2 "DiagKind": "sema_inherit_member_kind_inconsistent",
// ASSERT: scan-2 "DiagKind": "sema_interface_member_must_be_implemented",
// ASSERT: scan "Errors": 4,
