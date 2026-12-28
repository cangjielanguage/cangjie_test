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

// A conditional path to a derived interface must not remove the unconditional
// path to its parent. Both paths use the same default method here.
interface Marker {}
class Good <: Marker {}
class Bad {}
interface Value { func read(): Int64 { 19 } }
interface Derived <: Value {}
class Container<T> {}
extend<T> Container<T> <: Value {}
extend<T> Container<T> <: Derived where T <: Marker {}

func hasValue(value: Any): Bool { value is Value }
func hasDerived(value: Any): Bool { value is Derived }
func read(value: Any): Int64 { (value as Value).getOrThrow().read() }

main(): Int64 {
    if (!hasValue(Container<Bad>())) { return 1 }
    if (hasDerived(Container<Bad>())) { return 2 }
    if (read(Container<Bad>()) != 19) { return 3 }
    if (!hasValue(Container<Good>())) { return 4 }
    if (!hasDerived(Container<Good>())) { return 5 }
    if (read(Container<Good>()) != 19) { return 6 }
    return 0
}
