/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// Issue 1184: ArrayList(Collection) must derive its logical size from the
// materialised storage, not from the source size declaration. A source whose
// size disagrees with toArray() otherwise creates ghost elements or hides
// elements from size/get/iteration.
// EXEC: %compiler %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// EXEC: %run %run_opt %n.%suffix %run_utest_opt %run_args

import std.collection.*

class DeclaredSizeCollection <: Collection<Int64> {
    private let values: Array<Int64>
    private let declaredSize: Int64

    init(values: Array<Int64>, declaredSize: Int64) {
        this.values = values
        this.declaredSize = declaredSize
    }

    public prop size: Int64 {
        get() {
            declaredSize
        }
    }

    public func isEmpty(): Bool {
        declaredSize == 0
    }

    public func iterator(): Iterator<Int64> {
        values.iterator()
    }

    public func toArray(): Array<Int64> {
        values.clone()
    }
}

func collectInts(values: Collection<Int64>): Array<Int64> {
    let out = ArrayList<Int64>()
    for (v in values) {
        out.add(v)
    }
    return out.toArray()
}

func expectExactInts(values: Collection<Int64>, expected: Array<Int64>): Unit {
    @Expect(values.size, expected.size)
    @Expect(values.isEmpty(), expected.isEmpty())
    // Exercise ArrayListIterator.next() before any toArray()/get check: a
    // mismatched logical size used to let it read past the storage.
    let iter = values.iterator()
    for (expectedValue in expected) {
        @Expect(iter.next(), Some(expectedValue))
    }
    @Expect(iter.next().isNone(), true)
    @Expect(values.toArray(), expected)
    @Expect(collectInts(values), expected)
}

func expectArrayListInts(list: ArrayList<Int64>, expected: Array<Int64>): Unit {
    expectExactInts(list, expected)
    for (i in 0..expected.size) {
        @Expect(list.get(i), Some(expected[i]))
    }
    @Expect(list.get(expected.size).isNone(), true)
}

@Test
class ArrayListCollectionCtorSizeTest {
    @TestCase
    func testOverDeclaredSourceHasNoGhostElements(): Unit {
        let source = DeclaredSizeCollection([100, 101, 102], 10)
        let list = ArrayList<Int64>(source)
        @Expect(list.size, 3)
        @Expect(list.capacity, 3)
        expectArrayListInts(list, [100, 101, 102])
        @Expect(list.get(3).isNone(), true)
    }

    @TestCase
    func testUnderDeclaredSourceKeepsAllMaterialisedElements(): Unit {
        let values = Array<Int64>(10, {i: Int64 => 100 + i})
        let source = DeclaredSizeCollection(values, 3)
        let list = ArrayList<Int64>(source)
        @Expect(list.size, 10)
        expectArrayListInts(list, values)
    }

    @TestCase
    func testEmptyOverDeclaredSourceStaysEmpty(): Unit {
        let source = DeclaredSizeCollection([], 4)
        let list = ArrayList<Int64>(source)
        @Expect(list.size, 0)
        @Expect(list.isEmpty(), true)
        @Expect(list.toArray(), [])
        @Expect(list.iterator().next().isNone(), true)
    }

    @TestCase
    func testExactSizedSourceIsUnchanged(): Unit {
        let values: Array<Int64> = [1, 2, 3]
        let source = DeclaredSizeCollection(values, 3)
        let list = ArrayList<Int64>(source)
        @Expect(list.size, 3)
        expectArrayListInts(list, values)
    }

    @TestCase
    func testArrayBackedCollectionIsUnaffected(): Unit {
        let source: Collection<Int64> = [7, 8, 9]
        let list = ArrayList<Int64>(source)
        @Expect(list.size, 3)
        expectArrayListInts(list, [7, 8, 9])
    }
}
