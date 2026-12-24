// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// EXEC: %run %output
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// EXEC: %run %output

interface Value<T> {
    func get(): T
}

class Impl<T> <: Value<T> {
    let value: T

    init(value: T) {
        this.value = value
    }

    public func get(): T {
        value
    }
}

open class Base<A, B> {
    public let first: Value<A>
    public let second: Value<B>

    init(first: Impl<A>, second: Impl<B>) {
        this.first = first
        this.second = second
    }
}

open class Mid<X, Y> <: Base<Y, (X, Y)> {
    init(first: Impl<Y>, second: Impl<(X, Y)>) {
        super(first, second)
    }

    func firstFromMid(): Y {
        first.get()
    }

    func secondFromMid(): (X, Y) {
        second.get()
    }
}

class StringLeaf <: Mid<Int64, String> {
    init() {
        super(Impl<String>("first"), Impl<(Int64, String)>((42, "second")))
    }

    func firstFromLeaf(): String {
        first.get()
    }

    func secondFromLeaf(): (Int64, String) {
        second.get()
    }
}

class IntLeaf <: Mid<Bool, Int64> {
    init() {
        super(Impl<Int64>(7), Impl<(Bool, Int64)>((true, 19)))
    }

    func secondFromLeaf(): (Bool, Int64) {
        second.get()
    }
}

main(): Int64 {
    let s = StringLeaf()
    let pair = s.secondFromLeaf()
    let inheritedPair = s.secondFromMid()
    if (s.firstFromLeaf() != "first" || s.firstFromMid() != "first" ||
        pair[0] != 42 || pair[1] != "second" || inheritedPair[0] != 42 || inheritedPair[1] != "second") {
        return 1
    }
    let i = IntLeaf()
    let otherPair = i.secondFromLeaf()
    let otherInheritedPair = i.secondFromMid()
    if (i.firstFromMid() != 7 || !otherPair[0] || otherPair[1] != 19 ||
        !otherInheritedPair[0] || otherInheritedPair[1] != 19) {
        return 2
    }
    return 0
}
