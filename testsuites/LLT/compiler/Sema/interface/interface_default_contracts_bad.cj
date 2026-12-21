// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %diag_json --error-count-limit=all %f -o %output

open class Bound {}
class Other {}

interface AUnconstrained { func accept<T>(x: T): Int64 }
interface ZConstrainedDefault { func accept<T>(x: T): Int64 where T <: Bound { 1 } }
class NarrowDefault <: AUnconstrained & ZConstrainedDefault {}
struct NarrowDefaultStruct <: AUnconstrained & ZConstrainedDefault {}
class NarrowDefaultExtension {}
extend NarrowDefaultExtension <: AUnconstrained & ZConstrainedDefault {}
class NarrowDefaultGeneric<T> <: AUnconstrained & ZConstrainedDefault {}

interface InheritedConstrainedDefault <: ZConstrainedDefault {}
class NarrowInheritedDefault <: AUnconstrained & InheritedConstrainedDefault {}
interface CombinedWithNarrowDefault <: AUnconstrained & ZConstrainedDefault {}
class NarrowCombinedDefault <: CombinedWithNarrowDefault {}

interface AConstrainedDefault { func accept<U>(x: U): Int64 where U <: Bound { 1 } }
interface ZUnconstrained { func accept<T>(x: T): Int64 }
class NarrowDefaultFirst <: AConstrainedDefault & ZUnconstrained {}

interface AConstRequired { const func value(): Int64 }
interface ZNonConstDefault { func value(): Int64 { 1 } }
class NonConstDefault <: AConstRequired & ZNonConstDefault {}

interface ANonConstDefault { func value(): Int64 { 1 } }
interface ZConstRequired { const func value(): Int64 }
class NonConstDefaultFirst <: ANonConstDefault & ZConstRequired {}

interface BConstrained { func accept<T>(x: T): Int64 where T <: Bound }
interface CombinedRequirements <: AUnconstrained & BConstrained {}
class NarrowDefaultAfterMerge <: CombinedRequirements & ZConstrainedDefault {}

interface StaticUnconstrained { static func accept<T>(x: T): Int64 }
interface StaticConstrainedDefault { static func accept<U>(x: U): Int64 where U <: Bound { 1 } }
class NarrowStaticDefault <: StaticUnconstrained & StaticConstrainedDefault {}

interface RequiresOther { func accept<T>(x: T): Int64 where T <: Other }
abstract class DeferredRequirements <: RequiresOther & ZConstrainedDefault {}
class MissingAfterAbstractClass <: DeferredRequirements {}

interface Marker {}
interface RequiresBound { func accept<T>(x: T): Int64 where T <: Bound }
interface DefaultRequiresBoth { func accept<T>(x: T): Int64 where T <: Bound & Marker { 1 } }
class MissingMultipleBounds <: RequiresBound & DefaultRequiresBoth {}

abstract class DeferredConst <: AConstRequired & ZNonConstDefault {}
class MissingConstAfterAbstractClass <: DeferredConst {}

interface AGenericDefault { func choose<T>(x: T): Int64 { 1 } }
interface ZBoundDefault { func choose<T>(x: T): Int64 where T <: Bound { 2 } }
class BoundedDefaultLast <: AGenericDefault & ZBoundDefault {}
interface ABoundDefault { func choose<T>(x: T): Int64 where T <: Bound { 2 } }
interface ZGenericDefault { func choose<T>(x: T): Int64 { 1 } }
class UnboundedDefaultLast <: ABoundDefault & ZGenericDefault {}
interface IndirectGenericDefault <: AGenericDefault {}
class IndirectDefaultConflict <: IndirectGenericDefault & ZBoundDefault {}

interface AConstDefault { const func calculate(): Int64 { 1 } }
interface ZPlainDefault { func calculate(): Int64 { 2 } }
class PlainDefaultLast <: AConstDefault & ZPlainDefault {}
interface APlainDefault { func calculate(): Int64 { 2 } }
interface ZConstDefault { const func calculate(): Int64 { 1 } }
class ConstDefaultLast <: APlainDefault & ZConstDefault {}
interface IndirectConstDefault <: AConstDefault {}
class IndirectConstConflict <: IndirectConstDefault & ZPlainDefault {}

main() {}

// ASSERT: scan-12 "DiagKind": "sema_class_need_abstract_modifier_or_func_need_impl"
// ASSERT: scan-2 "DiagKind": "sema_need_member_implementation"
// ASSERT: scan-6 "DiagKind": "sema_interface_member_must_be_implemented"
// ASSERT: scan "Errors": 20,
