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

struct SVar <: Hashable & Equatable<SVar> {
    var v: Int64
    init(v: Int64) { this.v = v }
    public func hashCode(): Int64 { v }
    public operator func ==(right: SVar): Bool { v == right.v }
}

struct SArr <: Hashable & Equatable<SArr> {
    let arr: Array<Int64>
    init(arr: Array<Int64>) { this.arr = arr }
    public func hashCode(): Int64 {
        var h = 17
        for (x in arr) { h = h * 31 + x }
        return h
    }
    public operator func ==(right: SArr): Bool { arr == right.arr }
}

@Test
class TestStructRefKeyOrphan {
    @TestCase
    func structRefFieldKeyOrphanAfterAliasMutate(): Unit {
        let m = HashMap<SArr, Int64>()
        let a = ArrayList<Int64>()
        a.add(1)
        a.add(2)
        let k = SArr(a.toArray())
        m.add(k, 100)
        let alias = k.arr
        alias[0] = 42
        let found = m.get(k)
        let removed = m.remove(k)
        @Expect(found.isNone(), true)
        @Expect(removed.isNone(), true)
        @Expect(m.size, 1)
    }

    @TestCase
    func structRefFieldKeyOrphanHashSet(): Unit {
        let hs = HashSet<SArr>()
        let b = [1, 2, 3]
        let k = SArr(b)
        hs.add(k)
        b[0] = 99
        @Expect(hs.contains(k), false)
        @Expect(hs.remove(k), false)
        @Expect(hs.size, 1)
    }

    @TestCase
    func pureValueStructKeyCopyIsolation(): Unit {
        let m = HashMap<SVar, Int64>()
        var k = SVar(1)
        m.add(k, 100)
        k.v = 999
        @Expect(m.get(SVar(1)) == Some(100), true)
        @Expect(m.size, 1)
    }
}
