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
// EXEC: %compiler %cmp_opt %f %enableO2 --output-type=staticlib -o %n.a

interface Marker {}
class Marked <: Marker {}
class Unmarked {}

interface Extra { func extra(): Int64 }

public class Container<T> <: Collection<T> {
    public init() {}

    public init(other: Collection<T>) {
        let _ = other.toArray()
    }

    public prop size: Int64 { get() { 0 } }

    public func isEmpty(): Bool { true }

    public func iterator(): Iterator<T> {
        let empty: Array<T> = []
        empty.iterator()
    }

    // Inlining the constructor leaves a virtual call on Container<T>, whose
    // conditional extension is unresolved until T is instantiated.
    @Frozen
    public func clone(): Container<T> {
        Container<T>(this)
    }
}

extend<T> Container<T> <: Extra where T <: Marker {
    public func extra(): Int64 { 29 }
}

main(): Int64 {
    if (Container<Marked>().clone().size != 0) { return 1 }
    if (Container<Unmarked>().clone().size != 0) { return 2 }
    if (Container<Marked>().extra() != 29) { return 3 }
    return 0
}
