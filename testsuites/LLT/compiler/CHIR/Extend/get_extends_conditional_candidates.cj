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

// Generating a generic declaration must retain every conditional extension.
// Resolving an actual instantiation must reject the extensions whose bounds fail.
interface LeftMarker {}
interface RightMarker {}
class Left <: LeftMarker {}
class Right <: RightMarker {}
class Both <: LeftMarker & RightMarker {}
class Neither {}

interface LeftValue { func left(): Int64 }
interface RightValue { func right(): Int64 }
class Container<T> {}

extend<T> Container<T> <: LeftValue where T <: LeftMarker {
    public func left(): Int64 { 11 }
}

extend<T> Container<T> <: RightValue where T <: RightMarker {
    public func right(): Int64 { 22 }
}

func check(value: Any, left: Bool, right: Bool): Bool {
    if ((value is LeftValue) != left || (value is RightValue) != right) {
        return false
    }
    if (left && (value as LeftValue).getOrThrow().left() != 11) {
        return false
    }
    if (right && (value as RightValue).getOrThrow().right() != 22) {
        return false
    }
    return true
}

func readLeft<T>(value: Container<T>): Int64 where T <: LeftMarker {
    value.left()
}

func readBoth<T>(value: Container<T>): Int64 where T <: LeftMarker & RightMarker {
    let left: LeftValue = value
    let right: RightValue = value
    left.left() + right.right()
}

main(): Int64 {
    if (!check(Container<Left>(), true, false)) { return 1 }
    if (!check(Container<Right>(), false, true)) { return 2 }
    if (!check(Container<Neither>(), false, false)) { return 3 }
    if (readLeft(Container<Left>()) != 11) { return 4 }
    if (!check(Container<Both>(), true, true)) { return 5 }
    if (readBoth(Container<Both>()) != 33) { return 6 }
    return 0
}
