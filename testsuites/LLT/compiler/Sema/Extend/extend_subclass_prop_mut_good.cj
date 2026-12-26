// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output

interface X {}
interface Y {}

interface Writable { mut prop p: Int64 { get() { 1 } set(_) {} } }
interface ReadOnly { prop p: Int64 { get() { 2 } } }
interface Writer { mut prop p: Int64 }
interface Reader { prop p: Int64 }

class OnlyX <: X {}
class OnlyY <: Y {}

open class BaseA<T> {}
extend<T> BaseA<T> <: ReadOnly where T <: Y {}
extend<T> BaseA<T> <: Writable where T <: X {}
class WriteOnly <: BaseA<OnlyX> & Writer {}
class ReadOnlyChild <: BaseA<OnlyY> & Reader {}

main() {}
