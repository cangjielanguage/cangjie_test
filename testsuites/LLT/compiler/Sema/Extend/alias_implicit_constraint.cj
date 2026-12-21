// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %output | compare %f

interface IA { func fa(): Int64 }
class Box<A> where A <: IA {
    public let a: A
    public init(a: A) { this.a = a }
}
type Intermediate<V> = Box<V>
type BoxAlias<U> = Intermediate<U>
extend<T> BoxAlias<T> {
    public func getA(): Int64 { a.fa() }
}
class Impl <: IA { public func fa(): Int64 { 42 } }
main() { println(BoxAlias<Impl>(Impl()).getA()) }

// ASSERT: scan 42
