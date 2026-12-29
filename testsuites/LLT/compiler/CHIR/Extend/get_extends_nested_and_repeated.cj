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
class Good <: Marker {}
class Bad {}
class Box<T> {}
class Outer<T> {}
class Pair<T, U> {}
interface Nested { func nested(): Int64 }
interface Repeated { func repeated(): Int64 }

extend<R> Outer<Box<R>> <: Nested where R <: Marker {
    public func nested(): Int64 { 31 }
}

extend<R> Pair<R, R> <: Repeated {
    public func repeated(): Int64 { 47 }
}

func hasNested(value: Any): Bool { value is Nested }
func hasRepeated(value: Any): Bool { value is Repeated }

// Unknown type arguments must retain the conditional extension without assuming it applies.
func genericHasNested<T>(value: Outer<T>): Bool { value is Nested }
func genericHasRepeated<T, U>(value: Pair<T, U>): Bool { value is Repeated }

func nestedValue<T>(value: Outer<Box<T>>): Int64 where T <: Marker {
    value.nested()
}

main(): Int64 {
    if (!hasNested(Outer<Box<Good>>())) { return 1 }
    if (hasNested(Outer<Box<Bad>>())) { return 2 }
    if (hasNested(Outer<Bad>())) { return 3 }
    if (nestedValue(Outer<Box<Good>>()) != 31) { return 4 }
    if (!hasRepeated(Pair<Int64, Int64>())) { return 5 }
    if (hasRepeated(Pair<Int64, Bool>())) { return 6 }
    let repeated: Repeated = Pair<Int64, Int64>()
    if (repeated.repeated() != 47) { return 7 }
    if (!genericHasNested(Outer<Box<Good>>())) { return 8 }
    if (genericHasNested(Outer<Box<Bad>>())) { return 9 }
    if (genericHasNested(Outer<Bad>())) { return 10 }
    if (!genericHasRepeated(Pair<Int64, Int64>())) { return 11 }
    if (genericHasRepeated(Pair<Int64, Bool>())) { return 12 }
    return 0
}
