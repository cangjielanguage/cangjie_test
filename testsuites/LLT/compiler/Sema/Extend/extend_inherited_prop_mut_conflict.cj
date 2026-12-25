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

class First<T> {}
extend<T> First<T> <: ReadOnly where T <: Y {}
extend<T> First<T> <: Writable where T <: X {}
extend<T> First<T> <: Writer where T <: X & Y {}

class Second<T> {}
extend<T> Second<T> <: Writable where T <: X {}
extend<T> Second<T> <: ReadOnly where T <: Y {}
extend<T> Second<T> <: Writer where T <: X & Y {}

class Third<T> {}
extend<T> Third<T> <: ReadOnly where T <: Y {}
extend<T> Third<T> <: Writable where T <: X {}
extend<T> Third<T> <: Reader where T <: X & Y {}

class Fourth<T> {}
extend<T> Fourth<T> <: Writable where T <: X {}
extend<T> Fourth<T> <: ReadOnly where T <: Y {}
extend<T> Fourth<T> <: Reader where T <: X & Y {}

class SingleVisible<T> {}
extend<T> SingleVisible<T> <: Writable where T <: X {}
extend<T> SingleVisible<T> <: ReadOnly where T <: Y {}
extend<T> SingleVisible<T> <: Writer where T <: X {}
extend<T> SingleVisible<T> <: Reader where T <: Y {}

main() {}

// ASSERT: scan-4 "DiagKind": "sema_inherit_prop_mut_conflict"
// ASSERT: scan-4 "Message": "mutable property declared here"
// ASSERT: scan-4 "Message": "read-only property declared here"
// ASSERT: scan "Errors": 4,
