// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args

interface Marker {}
class Token <: Marker {}
open class Base<T, U> {}
extend<T, U> Base<T, U> where T <: Marker {
    public func value(): Int64 { 1 }
}
open class Middle<T, U> <: Base<T, U> {}

class Direct<X> <: Base<Int64, X> {
    public func value(): Int64 { 2 }
}
class Indirect<X> <: Middle<Int64, X> {
    public func value(): Int64 { 3 }
}

extend<U> Base<String, U> {
    public func partial(): Int64 { 1 }
}
extend Base<String, String> {
    public func fixed(): Int64 { 1 }
}
class FixedDirect<X> <: Base<Int64, X> {
    public func partial(): Int64 { 2 }
    public func fixed(): Int64 { 2 }
}
class FixedIndirect<X> <: Middle<Int64, X> {
    public func partial(): Int64 { 2 }
}

extend Base<Array<String>, String> {
    public func nested(): Int64 { 1 }
}

class Nested<X> <: Base<Array<X>, Int64> {
    public func partial(): Int64 { 4 }
}

class FixedNested<X> <: Base<Array<Int64>, X> {
    public func nested(): Int64 { 5 }
}

main(): Int64 {
    if (Nested<Int64>().partial() != 4 || FixedNested<String>().nested() != 5) {
        return 2
    }
    let direct = FixedDirect<String>()
    if (direct.partial() != 2 || direct.fixed() != 2 || FixedIndirect<String>().partial() != 2) {
        return 3
    }
    if (Direct<String>().value() != 2 || Indirect<String>().value() != 3) {
        return 1
    }
    if (Middle<Token, String>().value() == 1) { 0 } else { 2 }
}
