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

class Box {
    var v: Int64
    init(v: Int64) {
        this.v = v
    }
}

struct P {
    var x: Int64
    init(x: Int64) {
        this.x = x
    }
}

struct Q {
    let b: Box
    init(b: Box) {
        this.b = b
    }
}

@Test
class TestCollectionValueOption {
    @TestCase
    func hashMapNoneValueDistinguishable(): Unit {
        let hm = HashMap<Int64, Option<Int64>>()
        hm.add(1, None)
        hm.add(2, Some(5))
        @Expect(hm.size, 2)
        @Expect(hm.contains(1), true)
        @Expect(hm.get(1).isSome(), true)
        @Expect(hm.get(1).getOrThrow().isNone(), true)
        @Expect(hm.get(2).getOrThrow().getOrThrow(), 5)
        @Expect(hm.get(3).isNone(), true)
    }

    @TestCase
    func hashMapNoneValueRemoveReturnsSomeNone(): Unit {
        let hm = HashMap<Int64, Option<Int64>>()
        hm.add(1, None)
        let r = hm.remove(1)
        @Expect(r.isSome(), true)
        @Expect(r.getOrThrow().isNone(), true)
        @Expect(hm.size, 0)
    }

    @TestCase
    func hashMapIterateNoneEntriesAndRemoveIf(): Unit {
        let hm = HashMap<Int64, Option<Int64>>()
        hm.add(1, None)
        hm.add(2, Some(5))
        var noneCnt = 0
        var someCnt = 0
        for (kv in hm) {
            if (kv[1].isNone()) { noneCnt += 1 } else { someCnt += 1 }
        }
        @Expect(noneCnt, 1)
        @Expect(someCnt, 1)
        hm.removeIf({ k, v => v.isNone() })
        @Expect(hm.size, 1)
        @Expect(hm.contains(2), true)
    }

    @TestCase
    func optionAsKeyNoneLookup(): Unit {
        let hk = HashMap<Option<Int64>, Int64>()
        hk.add(None, 100)
        hk.add(Some(3), 300)
        @Expect(hk.size, 2)
        @Expect(hk.get(None).getOrThrow(), 100)
        @Expect(hk.get(Some(3)).getOrThrow(), 300)
    }

    @TestCase
    func optionAsSetElementNoneUnique(): Unit {
        let sk = HashSet<Option<Int64>>()
        sk.add(None)
        sk.add(Some(1))
        sk.add(None)
        @Expect(sk.size, 2)
        @Expect(sk.contains(None), true)
    }

    @TestCase
    func optionSetMixed65Elements(): Unit {
        let big = HashSet<Option<Int64>>()
        for (i in 0..64) { big.add(Some(i)) }
        big.add(None)
        @Expect(big.size, 65)
        for (i in 0..64) {
            @Expect(big.contains(Some(i)), true)
        }
        @Expect(big.contains(None), true)
    }

    @TestCase
    func structElementCopySemantics(): Unit {
        let al = ArrayList<P>()
        al.add(P(1))
        var p = al.get(0).getOrThrow()
        p.x = 99
        @Expect(al.get(0).getOrThrow().x, 1)
        var pv = al[0]
        pv.x = 42
        @Expect(al[0].x, 1)
    }

    @TestCase
    func structRefFieldShallowShare(): Unit {
        let b = Box(7)
        let alq = ArrayList<Q>()
        alq.add(Q(b))
        let qout = alq.get(0).getOrThrow()
        qout.b.v = 88
        @Expect(alq.get(0).getOrThrow().b.v, 88)
    }
}
