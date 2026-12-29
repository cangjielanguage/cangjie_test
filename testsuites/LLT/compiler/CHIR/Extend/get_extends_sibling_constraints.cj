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

// Shape-compatible sibling extensions must not contribute methods when their
// where clauses are not implied by the extension whose vtable is being built.
interface LeftMarker {}
interface RightMarker {}
class Left <: LeftMarker {}
class Right <: RightMarker {}
class Neither {}
interface LeftValue { func read(): Int64 { 11 } }
interface RightValue { func read(): Int64 { 22 } }
class Container<T> {}
extend<T> Container<T> <: LeftValue where T <: LeftMarker {}
extend<T> Container<T> <: RightValue where T <: RightMarker {}

func readLeft(value: Any): Int64 {
    (value as LeftValue).getOrThrow().read()
}

func readRight(value: Any): Int64 {
    (value as RightValue).getOrThrow().read()
}

func hasValue(value: Any): Bool { value is LeftValue || value is RightValue }

main(): Int64 {
    if (readLeft(Container<Left>()) != 11) { return 1 }
    if (readRight(Container<Right>()) != 22) { return 2 }
    if (hasValue(Container<Neither>())) { return 3 }
    return 0
}
