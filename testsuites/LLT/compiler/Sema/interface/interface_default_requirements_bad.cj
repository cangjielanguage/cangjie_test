// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %diag_json --error-count-limit=all %f -o %output

interface Writable { mut prop value: Int64 }
interface ReadOnly { prop value: Int64 { get() { 1 } } }
class MissingSetter <: Writable & ReadOnly {}
class MissingSetterReversed <: ReadOnly & Writable {}
struct MissingSetterStruct <: Writable & ReadOnly {}
class MissingSetterExtension {}
extend MissingSetterExtension <: Writable & ReadOnly {}

open class Base {}
class Derived <: Base {}

interface RequiresDerived { func make(): Derived }
interface ReturnsBase { func make(): Base { Base() } }
class IncompatibleDefaults <: RequiresDerived & ReturnsBase {}
class IncompatibleDefaultsReversed <: ReturnsBase & RequiresDerived {}
class IncompatibleDefaultExtension {}
extend IncompatibleDefaultExtension <: RequiresDerived & ReturnsBase {}

interface RequiresDerivedStatic { static func create(): Derived }
interface ReturnsBaseStatic { static func create(): Base { Base() } }
class IncompatibleStaticDefaults <: RequiresDerivedStatic & ReturnsBaseStatic {}
class IncompatibleStaticDefaultsReversed <: ReturnsBaseStatic & RequiresDerivedStatic {}

abstract class AbstractRequirements {
    public func make(): Derived
    public mut prop value: Int64
}
abstract class DeferredRequirements <: AbstractRequirements {}
class MissingAbstractMembers <: DeferredRequirements {}

class AbstractSetterWithReadOnlyDefault <: AbstractRequirements & ReadOnly {
    public override func make(): Derived { Derived() }
}
class AbstractMethodWithWiderDefault <: AbstractRequirements & ReturnsBase {
    public mut override prop value: Int64 {
        get() { 0 }
        set(v) { let _ = v }
    }
}

main() {}

// ASSERT: scan-4 "DiagKind": "sema_inherit_prop_mut_conflict"
// ASSERT: scan-1 "DiagKind": "sema_class_need_abstract_modifier_or_func_need_impl"
// ASSERT: scan-5 "DiagKind": "sema_inherit_member_type_inconsistent"
// ASSERT: scan-2 "DiagKind": "sema_invalid_override_or_redefine_member_in_interface"
// ASSERT: scan-1 "DiagKind": "sema_property_have_same_declaration_in_inherit_immut"
// ASSERT: scan "Errors": 13,
