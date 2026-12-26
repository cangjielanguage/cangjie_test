// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %diag_json %f -o %output

interface X {}
interface Y {}

interface Writable { mut prop p: Int64 { get() { 1 } set(_) {} } }
interface ReadOnly { prop p: Int64 { get() { 2 } } }
interface Writer { mut prop p: Int64 }
interface Reader { prop p: Int64 }

class Both <: X & Y {}

open class BaseA<T> {}
extend<T> BaseA<T> <: ReadOnly where T <: Y {}
extend<T> BaseA<T> <: Writable where T <: X {}
class WriteA <: BaseA<Both> & Writer {}
class ReadA <: BaseA<Both> & Reader {}

open class BaseB<T> {}
extend<T> BaseB<T> <: Writable where T <: X {}
extend<T> BaseB<T> <: ReadOnly where T <: Y {}
class WriteB <: BaseB<Both> & Writer {}
class ReadB <: BaseB<Both> & Reader {}

main() {}

// ASSERT: scan-4 "DiagKind": "sema_inherit_prop_mut_conflict"
// ASSERT: scan "Errors": 4,
