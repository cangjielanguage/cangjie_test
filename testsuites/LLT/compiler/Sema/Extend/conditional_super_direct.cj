// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args

interface Marker {}
class Token <: Marker {}
open class Base<T> {}

extend<T> Base<T> where T <: Marker {
    public func value(): Int64 { 1 }
}

class Child <: Base<Int64> {
    public func value(): Int64 { 2 }
}

main(): Int64 {
    if (Child().value() == 2 && Base<Token>().value() == 1) { 0 } else { 1 }
}
