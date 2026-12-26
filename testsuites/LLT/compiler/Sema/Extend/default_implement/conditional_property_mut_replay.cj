// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %diag_json %f -o %output
// ASSERT: scan-1 "DiagKind": "sema_inherit_prop_mut_conflict"
// ASSERT: scan-1 "DiagKind": "sema_interface_member_must_be_implemented"
// ASSERT: scan "Errors": 2,

interface X {}
interface Y {}
class Both <: X & Y {}
interface Writable { mut prop p: Int64 { get() { 1 } set(_) {} } }
interface ReadOnly { prop p: Int64 { get() { 2 } } }
interface Reader { prop p: Int64 }

open class Base<T> {}
extend<T> Base<T> <: ReadOnly where T <: Y {}
extend<T> Base<T> <: Writable where T <: X {}

// The subclass already reports conflicting mutability. A separate use must still diagnose the defaults.
class Child <: Base<Both> & Reader {}
main() {
    let _ = Base<Both>()
}
