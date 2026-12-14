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
    public init() { super("boom") }
}

var calls = 0
var throwAt = 0

func boomPred(x: Int64): Bool {
    calls += 1
    if (calls >= throwAt) { throw Boom() }
    return x % 2 == 0
}

func boomPredEntry(k: Int64, v: Int64): Bool {
    calls += 1
    if (calls >= throwAt) { throw Boom() }
    return k % 2 == 0
}

let ORIGINAL: Array<Int64> = [10, 11, 12, 13, 14, 15]

func invariantsHold(got: Array<Int64>): Bool {
    let uniq = HashSet<Int64>()
    var dup = false
    var foreignFound = false
    var lostOdds = false
    for (x in got) {
        if (uniq.contains(x)) { dup = true }
        uniq.add(x)
        if (x < 10 || x > 15) { foreignFound = true }
    }
    for (x in ORIGINAL) {
        if (x % 2 == 1 && !uniq.contains(x)) { lostOdds = true }
    }
    return !dup && !foreignFound && !lostOdds
}

@Test
class TestRemoveIfPartialRemovalHealthy {
    @TestCase
    func linkedListThrowSweepNoDup(): Unit {
        var allHold = true
        for (p in 1..14) {
            throwAt = p
            calls = 0
            let c = LinkedList<Int64>()
            for (x in ORIGINAL) { c.addLast(x) }
            try { c.removeIf(boomPred) } catch (e: Exception) { }
            if (!invariantsHold(c.toArray())) { allHold = false }
        }
        @Expect(allHold, true)
    }

    @TestCase
    func hashSetThrowSweepNoDup(): Unit {
        var allHold = true
        for (p in 1..14) {
            throwAt = p
            calls = 0
            let c = HashSet<Int64>()
            c.add(all: ArrayList<Int64>(ORIGINAL))
            try { c.removeIf(boomPred) } catch (e: Exception) { }
            if (!invariantsHold(c.toArray())) { allHold = false }
        }
        @Expect(allHold, true)
    }

    @TestCase
    func treeSetThrowSweepNoDup(): Unit {
        var allHold = true
        for (p in 1..14) {
            throwAt = p
            calls = 0
            let c = TreeSet<Int64>()
            c.add(all: ArrayList<Int64>(ORIGINAL))
            try { c.removeIf(boomPred) } catch (e: Exception) { }
            if (!invariantsHold(c.toArray())) { allHold = false }
        }
        @Expect(allHold, true)
    }

    @TestCase
    func hashMapThrowSweepNoDup(): Unit {
        var allHold = true
        for (p in 1..14) {
            throwAt = p
            calls = 0
            let m = HashMap<Int64, Int64>()
            for (x in ORIGINAL) { m.add(x, x * 10) }
            try { m.removeIf(boomPredEntry) } catch (e: Exception) { }
            var dup = false
            var lostOdds = false
            var badPair = false
            let seen = HashSet<Int64>()
            for ((k, v) in m) {
                if (seen.contains(k)) { dup = true }
                seen.add(k)
                if (v != k * 10) { badPair = true }
            }
            for (x in ORIGINAL) {
                if (x % 2 == 1 && !seen.contains(x)) { lostOdds = true }
            }
            if (dup || lostOdds || badPair) { allHold = false }
        }
        @Expect(allHold, true)
    }

    @TestCase
    func treeMapThrowSweepNoDup(): Unit {
        var allHold = true
        for (p in 1..14) {
            throwAt = p
            calls = 0
            let m = TreeMap<Int64, Int64>()
            for (x in ORIGINAL) { m.add(x, x * 10) }
            try { m.removeIf(boomPredEntry) } catch (e: Exception) { }
            var dup = false
            var lostOdds = false
            var badPair = false
            let seen = HashSet<Int64>()
            for ((k, v) in m) {
                if (seen.contains(k)) { dup = true }
                seen.add(k)
                if (v != k * 10) { badPair = true }
            }
            for (x in ORIGINAL) {
                if (x % 2 == 1 && !seen.contains(x)) { lostOdds = true }
            }
            if (dup || lostOdds || badPair) { allHold = false }
        }
        @Expect(allHold, true)
    }

    @TestCase
    func cleanRunExactlyEvenRemoved(): Unit {
        throwAt = 1000
        calls = 0
        let ll = LinkedList<Int64>()
        for (x in ORIGINAL) { ll.addLast(x) }
        ll.removeIf(boomPred)
        @Expect(ll.size, 3)
        let hs = HashSet<Int64>()
        hs.add(all: ArrayList<Int64>(ORIGINAL))
        hs.removeIf(boomPred)
        @Expect(hs.size, 3)
        let ts = TreeSet<Int64>()
        ts.add(all: ArrayList<Int64>(ORIGINAL))
        ts.removeIf(boomPred)
        @Expect(ts.size, 3)
    }
}
