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

interface Marker {}
interface Other {}
interface Produces<T> {}
class Good <: Other & Marker {}
class Element <: Other {}
class Plain {}
class Item <: Produces<Int64> {}
class Box<T> {}
class Outer<T> {}
class Pair<T, U> {}
interface Value { func value(): Int64 }
interface Dependent { func dependent(): Int64 }

extend<T> Box<T> <: Marker where T <: Other {}

extend<R> Outer<R> <: Value where R <: Marker {
    public func value(): Int64 { 101 }
}

extend<R, S> Pair<Box<R>, S> <: Dependent where R <: Produces<S> {
    public func dependent(): Int64 { 202 }
}

// The applicable bound may be one of several bounds of the actual parameter.
func intersection<T>(value: Outer<T>): Int64 where T <: Other & Marker {
    value.value()
}

// The requirement is Box<T> <: Marker; it must not become T <: Marker.
func compound<T>(value: Outer<Box<T>>): Int64 where T <: Other {
    value.value()
}

// The bound of T refers to a second parameter, which must also be substituted.
func dependent<T, U>(value: Pair<Box<T>, U>): Int64 where T <: Produces<U> {
    value.dependent()
}

func hasValue(value: Any): Bool { value is Value }
func hasDependent(value: Any): Bool { value is Dependent }

main(): Int64 {
    if (intersection(Outer<Good>()) != 101) { return 1 }
    if (compound(Outer<Box<Element>>()) != 101) { return 2 }
    if (!hasValue(Outer<Box<Element>>())) { return 3 }
    if (hasValue(Outer<Element>())) { return 4 }
    if (hasValue(Outer<Box<Plain>>())) { return 5 }
    if (dependent(Pair<Box<Item>, Int64>()) != 202) { return 6 }
    if (!hasDependent(Pair<Box<Item>, Int64>())) { return 7 }
    if (hasDependent(Pair<Box<Item>, Bool>())) { return 8 }
    if (hasDependent(Pair<Box<Plain>, Int64>())) { return 9 }
    return 0
}
