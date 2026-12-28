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
class Plain {}
class Holder<T> {}
interface Value { func value(): Int64 }

extend<R> Holder<R> <: Value where R <: Marker {
    public func value(): Int64 { 17 }
}

// An unbounded T must not establish T <: Marker for every instantiation.
func isMarker<T>(value: T): Bool { value is Marker }

func read<T>(value: Holder<T>): Int64 {
    match (value as Value) {
        case Some(view) => view.value()
        case None => -1
    }
}

func isAny<T>(value: T): Bool { value is Any }

main(): Int64 {
    if (isMarker(Plain())) { return 1 }
    if (!isMarker(Good())) { return 2 }
    if (read(Holder<Plain>()) != -1) { return 3 }
    if (read(Holder<Good>()) != 17) { return 4 }
    if (!isAny(Plain())) { return 5 }
    return 0
}
