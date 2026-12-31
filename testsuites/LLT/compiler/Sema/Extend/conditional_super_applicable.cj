// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

interface Marker {}
class Token <: Marker {}
open class Base<T> {}

extend<T> Base<T> where T <: Marker {
    public func value(): Int64 { 1 }
}

open class Middle<T> <: Base<T> {}
class Direct <: Base<Token> {
    public func value(): Int64 { 2 }
}
class Indirect <: Middle<Token> {
    public func value(): Int64 { 3 }
}

main() {}

// ASSERT: scan-2 error: cannot override function 'value' in extend of supertype
