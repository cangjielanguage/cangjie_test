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
extend Int64 <: Marker {}
interface PointerValue { func pointerValue(): Int64 }
interface BoolPointer { func boolPointer(): Int64 }

extend<T> CPointer<T> <: PointerValue where T <: CType & Marker {
    public func pointerValue(): Int64 { 23 }
}

extend CPointer<Bool> <: BoolPointer {
    public func boolPointer(): Int64 { 29 }
}

func pointerValue<T>(value: CPointer<T>): Int64 where T <: CType & Marker {
    value.pointerValue()
}

func hasPointerValue(value: Any): Bool { value is PointerValue }
func hasBoolPointer(value: Any): Bool { value is BoolPointer }

unsafe main(): Int64 {
    let integer = CPointer<Int64>()
    let boolean = CPointer<Bool>()
    if (pointerValue(integer) != 23) { return 1 }
    if (boolean.boolPointer() != 29) { return 2 }
    if (!hasPointerValue(integer)) { return 3 }
    if (hasPointerValue(boolean)) { return 4 }
    if (hasBoolPointer(integer)) { return 5 }
    if (!hasBoolPointer(boolean)) { return 6 }
    return 0
}
