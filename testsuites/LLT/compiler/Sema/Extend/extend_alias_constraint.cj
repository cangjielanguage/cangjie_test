// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %diag_json %f -o %output

class Box2 {
    public var v: Int64 = 42
}

open class Box {
    public var b: Box2 = Box2()
}

class Fake {
    public var raw: Int64 = 0xdeadbeef
}

interface I1 {
    func test(): Int64
}

open class A<T> {
    public let item: T

    public init(item: T) {
        this.item = item
    }
}

type AliasA<U> = A<U>

extend<T> AliasA<T> where T <: Box {
    public func test(): Int64 {
        item.b.v
    }
}

class B<T> <: A<T> & I1 {
    public init(item: T) {
        super(item)
    }
}

main() {
    let b: I1 = B<Fake>(Fake())
    println(b.test())
}

// ASSERT: scan-1 sema_interface_member_must_be_implemented
// ASSERT: scan "Errors": 1
