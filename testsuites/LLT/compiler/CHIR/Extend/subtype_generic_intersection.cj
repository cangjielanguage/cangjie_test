// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler %cmp_opt %f -o %n.o0
// RUN-EXEC: %run %run_opt %n.o0
// EXEC: %compiler %cmp_opt %f %enableO2 -o %n.o2
// RUN-EXEC: %run %run_opt %n.o2

interface Other {}
interface Marker { func value(): Int64 }
interface Derived <: Marker {}
class Both <: Other & Derived {
    public func value(): Int64 { 23 }
}
class Holder<T> {}
interface Value { func value(): Int64 }

extend<R> Holder<R> <: Value where R <: Marker {
    public func value(): Int64 { 31 }
}

// Either ordering must prove T <: Marker through Derived, despite the unrelated bound.
func unrelatedFirst<T>(value: Holder<T>): Int64 where T <: Other & Derived {
    value.value()
}

func unrelatedLast<T>(value: Holder<T>): Int64 where T <: Derived & Other {
    value.value()
}

func upcast<T>(value: T): Marker where T <: Other & Derived { value }

// A generic CType bound must be used before applying the concrete structural CType check.
unsafe func pointerIsNull<T>(value: CPointer<T>): Bool where T <: CType { (value + 0).isNull() }

unsafe main(): Int64 {
    if (unrelatedFirst(Holder<Both>()) != 31) { return 1 }
    if (unrelatedLast(Holder<Both>()) != 31) { return 2 }
    if (upcast(Both()).value() != 23) { return 3 }
    if (!pointerIsNull(CPointer<Int64>())) { return 4 }
    return 0
}
