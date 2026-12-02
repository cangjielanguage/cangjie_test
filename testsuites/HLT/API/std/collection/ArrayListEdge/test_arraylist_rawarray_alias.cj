/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args

import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
class TestArrayListRawArrayAlias {
    @TestCase
    func rawArrayLengthEqualsCapacity(): Unit {
        let a = ArrayList<Int64>([1, 2, 3])
        let raw = unsafe { a.getRawArray() }
        @Expect(raw.size, 3)
        @Expect(a.capacity, 3)
    }

    @TestCase
    func rawWriteVisibleThroughList(): Unit {
        let a = ArrayList<Int64>([1, 2, 3])
        let raw = unsafe { a.getRawArray() }
        raw[0] = 99
        @Expect(a.get(0).getOrThrow(), 99)
    }

    @TestCase
    func growthReallocatesBuffer(): Unit {
        let a = ArrayList<Int64>([1, 2, 3])
        let raw = unsafe { a.getRawArray() }
        a.add(4)
        @Expect(a.size, 4)
        @Expect(a.get(3).getOrThrow(), 4)
        @Expect(raw[0], 1)
        @Expect(raw[1], 2)
        @Expect(raw[2], 3)
    }

    @TestCase
    func oldRawBufferDetachedAfterGrowth(): Unit {
        let a = ArrayList<Int64>([1, 2, 3])
        let raw = unsafe { a.getRawArray() }
        a.add(4)
        raw[1] = 55
        @Expect(a.get(1).getOrThrow(), 2)
        @Expect(raw[1], 55)
    }

    @TestCase
    func defaultCapacity16(): Unit {
        let b = ArrayList<Int64>()
        b.add(10)
        let rawB = unsafe { b.getRawArray() }
        @Expect(rawB.size, 16)
        @Expect(b.capacity, 16)
    }

    @TestCase
    func growthChainRawView(): Unit {
        let b = ArrayList<Int64>()
        b.add(10)
        b.add(20)
        b.add(30)
        let rawB2 = unsafe { b.getRawArray() }
        @Expect(rawB2.size, 16)
        @Expect(rawB2[0], 10)
        @Expect(rawB2[1], 20)
        @Expect(rawB2[2], 30)
    }

    @TestCase
    func toArraySnapshotIndependent(): Unit {
        let a = ArrayList<Int64>([1, 2, 3])
        a.add(4)
        let snap = a.toArray()
        a.add(6)
        @Expect(snap.size, 4)
        @Expect(a.size, 5)
        let t = a.toArray()
        t[0] = 777
        @Expect(a.get(0).getOrThrow(), 1)
    }

    @TestCase
    func exactCapacityRawLenEqCap(): Unit {
        let s = ArrayList<Int64>([10, 20, 30, 40])
        let rawS = unsafe { s.getRawArray() }
        @Expect(rawS.size, 4)
        @Expect(s.capacity, 4)
    }
}
