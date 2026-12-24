// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %frontendCompiler %noColor %typecheck %f 2>&1 | compare %f

interface I<T> {
    func tag(x: T): String
}

class A<K, V> {}

extend<X> A<X, Int64> <: I<X> {
    public func tag(_: X): String { "from X,Int64" }
}

extend<Y> A<Int64, Y> <: I<Y> {
    public func tag(_: Y): String { "from Int64,Y" }
}

main() {
    let _ = A<Bool, Bool>()
    let _ = A<Bool, Int64>()
    let _ = A<Int64, Bool>()
    let a = A<Int64, Int64>()
    let i: I<Int64> = a
    println(i.tag(1))
}

// ASSERT: scan error: class 'A' inherits or implements duplicate interface 'I'
// ASSERT: scan extend_duplicate_interfaces11.cj:27:13:
// ASSERT: scan 1 error generated, 1 error printed.
