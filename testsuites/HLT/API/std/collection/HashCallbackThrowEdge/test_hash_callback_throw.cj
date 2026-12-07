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

class Boom <: Exception {
    public init() {
        super("boom")
    }
}

var hcCalls = 0
var hcThrowAt = 0

class HashCodeThrow <: Hashable & Equatable<HashCodeThrow> {
    let v: Int64
    init(v: Int64) {
        this.v = v
    }
    public func hashCode(): Int64 {
        hcCalls += 1
        if (hcThrowAt > 0 && hcCalls >= hcThrowAt) { throw Boom() }
        return v
    }
    public operator func ==(that: HashCodeThrow): Bool {
        this.v == that.v
    }
}

var eqCalls = 0
var eqThrowAt = 0

class EqualsThrow <: Hashable & Equatable<EqualsThrow> {
    let v: Int64
    init(v: Int64) {
        this.v = v
    }
    public func hashCode(): Int64 {
        return 7
    }
    public operator func ==(that: EqualsThrow): Bool {
        eqCalls += 1
        if (eqThrowAt > 0 && eqCalls >= eqThrowAt) { throw Boom() }
        return this.v == that.v
    }
}

@Test
class TestHashCallbackThrow {
    @TestCase
    func hashCodeThrowSweepOnHashMapAddAtomic(): Unit {
        for (p in 1..40) {
            let hm = HashMap<HashCodeThrow, Int64>()
            hcCalls = 0
            hcThrowAt = p
            try {
                for (i in 0..10) {
                    hm.add(HashCodeThrow(i), i)
                }
            } catch (e: Exception) { }
            hcThrowAt = 0
            hcCalls = 0
            var cnt = 0
            for (kv in hm) { cnt += 1 }
            @Expect(hm.size, cnt)
            hm.add(HashCodeThrow(100), 100)
            hm.add(HashCodeThrow(200), 200)
            @Expect(hm.get(HashCodeThrow(100)).getOrThrow(), 100)
            @Expect(hm.get(HashCodeThrow(200)).getOrThrow(), 200)
        }
    }

    @TestCase
    func hashCodeThrowSweepOnHashSetAddAtomic(): Unit {
        for (p in 1..40) {
            let hs = HashSet<HashCodeThrow>()
            hcCalls = 0
            hcThrowAt = p
            try {
                for (i in 0..10) {
                    hs.add(HashCodeThrow(i))
                }
            } catch (e: Exception) { }
            hcThrowAt = 0
            hcCalls = 0
            var cnt = 0
            for (x in hs) { cnt += 1 }
            @Expect(hs.size, cnt)
            hs.add(HashCodeThrow(100))
            hs.add(HashCodeThrow(200))
            @Expect(hs.contains(HashCodeThrow(100)), true)
            @Expect(hs.contains(HashCodeThrow(200)), true)
        }
    }

    @TestCase
    func hashCodeThrowReadonlyOpsPropagateIntact(): Unit {
        for (p in 1..4) {
            let hm = HashMap<HashCodeThrow, Int64>()
            hcThrowAt = 0
            for (i in 0..5) { hm.add(HashCodeThrow(i), i) }
            hcCalls = 0
            hcThrowAt = p
            try { let _ = hm.get(HashCodeThrow(2)) } catch (e: Exception) { }
            try { let _ = hm.contains(HashCodeThrow(2)) } catch (e: Exception) { }
            try { let _ = hm.remove(HashCodeThrow(2)) } catch (e: Exception) { }
            hcThrowAt = 0
            hcCalls = 0
            @Expect(hm.size, 5)
        }
        hcThrowAt = 0
        hcCalls = 0
        let hm2 = HashMap<HashCodeThrow, Int64>()
        for (i in 0..5) { hm2.add(HashCodeThrow(i), i) }
        let removed = hm2.remove(HashCodeThrow(2))
        @Expect(removed.isSome(), true)
        @Expect(hm2.size, 4)
    }

    @TestCase
    func equalsThrowSweepOnCollidingHashMapAddAtomic(): Unit {
        for (p in 1..30) {
            let hm = HashMap<EqualsThrow, Int64>()
            eqCalls = 0
            eqThrowAt = p
            try {
                for (i in 0..8) {
                    hm.add(EqualsThrow(i), i)
                }
            } catch (e: Exception) { }
            eqThrowAt = 0
            eqCalls = 0
            var cnt = 0
            for (kv in hm) { cnt += 1 }
            @Expect(hm.size, cnt)
            hm.add(EqualsThrow(100), 100)
            @Expect(hm.get(EqualsThrow(100)).getOrThrow(), 100)
        }
    }

    @TestCase
    func equalsThrowSweepOnHashSetOpsAtomic(): Unit {
        for (p in 1..30) {
            let hs = HashSet<EqualsThrow>()
            eqCalls = 0
            eqThrowAt = p
            try {
                for (i in 0..8) {
                    hs.add(EqualsThrow(i))
                }
            } catch (e: Exception) { }
            eqThrowAt = 0
            eqCalls = 0
            var cnt = 0
            for (x in hs) { cnt += 1 }
            @Expect(hs.size, cnt)
            hs.add(EqualsThrow(100))
            @Expect(hs.size >= 1, true)
        }
    }

    @TestCase
    func hashCodeThrowGetPropagatesIntact(): Unit {
        let hm = HashMap<HashCodeThrow, Int64>()
        hcThrowAt = 0
        for (i in 0..3) { hm.add(HashCodeThrow(i), i) }
        hcCalls = 0
        hcThrowAt = 1
        var threw = false
        try { let _ = hm.get(HashCodeThrow(1)) } catch (e: Exception) { threw = true }
        hcThrowAt = 0
        @Expect(threw, true)
        @Expect(hm.size, 3)
    }
}
