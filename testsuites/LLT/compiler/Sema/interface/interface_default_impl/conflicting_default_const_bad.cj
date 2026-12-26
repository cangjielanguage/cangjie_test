// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %diag_json --error-count-limit=all -Woff all %f 2>&1 | compare %f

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

interface J { func f(): Int64 { 5 } }
interface R { const func f(): Int64 }
interface Z { const func f(): Int64 { 6 } }
class HiddenDefault <: I2 & R & Z {}
class HiddenConflict <: I2 & J & R & Z {}

interface K <: I2 & R {}
interface Later <: K {}

class HiddenThroughInterface <: K & Z {}
class HiddenInReverseOrder <: I1 & K {}
class HiddenThroughTwoLevels <: Later & Z {}

interface Bound {}
interface Narrow { func g<T>(x: T): Int64 where T <: Bound { 1 } }
interface Required { func g<T>(x: T): Int64 }
interface Wide { func g<T>(x: T): Int64 { 2 } }
class HiddenGeneric <: Narrow & Required & Wide {}

interface GenericRequirement <: Narrow & Required {}

class HiddenGenericThroughInterface <: GenericRequirement & Wide {}

main() {}

// ASSERT: scan-2 "DiagKind": "sema_inherit_member_kind_inconsistent",
// ASSERT: scan-9 "DiagKind": "sema_interface_member_must_be_implemented",
// ASSERT: scan "Errors": 11,
