// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// (CJNATIVE) EXEC: %compiler %cmp_opt %f -o %output
// (CJNATIVE) RUN-EXEC-PIPE-1: %run %run_opt %output %run_args 2>&1 | compare %f
// (CJNATIVE) ASSERT: scan matching tuple: 1, 2
// (CJNATIVE) ASSERT: scan class tuple: 3, 4
// (CJNATIVE) ASSERT: scan IllegalTypeException: Invalid type for 'newValue': expected 'Tuple<Any, Any>', got 'Tuple<Int64, Int64>'.

import std.reflect.*

interface Marker {}

class Item <: Marker {
    public let value: Int64

    public init(value: Int64) {
        this.value = value
    }
}

class C {
    public var p: (Any, Any) = (Object(), Object())
    public var markers: (Marker, Marker) = (Item(0), Item(0))
}

main(): Int64 {
    let c = C()
    let cls = ClassTypeInfo.of(c)
    let field = cls.getInstanceVariable("p")

    let input: (Any, Any) = (1, 2)
    field.setValue(c, input)
    println("matching tuple: ${(c.p[0] as Int64).getOrThrow()}, ${(c.p[1] as Int64).getOrThrow()}")

    let items: (Item, Item) = (Item(3), Item(4))
    cls.getInstanceVariable("markers").setValue(c, items)
    println("class tuple: ${(c.markers[0] as Item).getOrThrow().value}, ${(c.markers[1] as Item).getOrThrow().value}")

    field.setValue(c, (1, 2))
    println("p0 is Object: ${c.p[0] is Object}")
    return 0
}
