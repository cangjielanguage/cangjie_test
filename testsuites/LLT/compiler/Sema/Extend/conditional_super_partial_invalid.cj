// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

interface Marker {}
class Token <: Marker {}
open class Base<T, U> {}
extend<T, U> Base<T, U> where T <: Marker {
    public func value(): Int64 { 1 }
}
open class Middle<T, U> <: Base<T, U> {}

class Applicable<X> <: Base<Token, X> {
    public func value(): Int64 { 2 }
}
class StillOpen<X> <: Middle<X, Int64> {
    public func value(): Int64 { 3 }
}
extend<U> Base<Int64, U> {
    public func matched(): Int64 { 1 }
}
class Matched<X> <: Base<Int64, X> {
    public func matched(): Int64 { 2 }
}
main() {}

// ASSERT: scan-2 error: cannot override function 'value' in extend of supertype
// ASSERT: scan error: cannot override function 'matched' in extend of supertype
