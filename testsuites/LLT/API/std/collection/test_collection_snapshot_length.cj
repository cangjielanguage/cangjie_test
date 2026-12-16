/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// AUDIT-711: the snapshot length follows the iterator, not the size estimate.
// Model a source that shrank between the size observation and iteration.
// EXEC: %compiler %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// EXEC: %run %run_opt %n.%suffix %run_utest_opt %run_args

import std.collection.*
import std.collection.concurrent.*

class EstimatedSnapshotSource <: Collection<Int64> {
    private let values: Array<Int64>
    private let estimate: Int64

    init(values: Array<Int64>, estimate: Int64) {
        this.values = values
        this.estimate = estimate
    }

    public prop size: Int64 {
        get() {
            estimate
        }
    }

    public func isEmpty(): Bool {
        values.isEmpty()
    }

    public func iterator(): Iterator<Int64> {
        values.iterator()
    }
}

@Test
class CollectionSnapshotsLengthTest {
    @TestCase
    func testDefaultToArrayUsesYieldedCount(): Unit {
        let source: Collection<Int64> = EstimatedSnapshotSource([1, 2, 3, 4], 8)

        let snapshot = source.toArray()
        @Expect(snapshot.size, 4)
        @Expect(snapshot, [1, 2, 3, 4])
    }

    @TestCase
    func testExactEstimatePreservesAllValues(): Unit {
        let values = Array<Int64>(64, { i: Int64 => i })
        let source: Collection<Int64> = EstimatedSnapshotSource(values, values.size)

        @Expect(source.toArray(), values)
    }

    @TestCase
    func testConcurrentHashMapSnapshotMatchesIteration(): Unit {
        let map = ConcurrentHashMap<Int64, Int64>()
        for (i in 0..40) {
            map.add(i, i * 10)
        }

        let collection: Collection<(Int64, Int64)> = map
        let snapshot = collection.toArray()
        @Expect(snapshot.size, 40)

        let seen = HashSet<Int64>()
        for ((key, value) in snapshot) {
            @Expect(value, key * 10)
            @Assert(!seen.contains(key))
            seen.add(key)
        }
        @Expect(seen.size, 40)
    }

    @TestCase
    func testEmptyCollectionSnapshotIsEmpty(): Unit {
        let empty: Array<Int64> = []
        let source: Collection<Int64> = EstimatedSnapshotSource(empty, 4)

        let snapshot = source.toArray()
        @Expect(snapshot.size, 0)
    }
}
