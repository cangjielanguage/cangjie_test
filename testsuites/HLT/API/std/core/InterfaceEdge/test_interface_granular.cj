/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %cmp_opt --experimental %f -o %output %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args 

import std.unittest.*
import std.unittest.testmacro.*

struct P6 <: Equal<P6> & NotEqual<P6> & Less<P6> & Greater<P6> & LessOrEqual<P6> & GreaterOrEqual<P6> {
    let v: Int64
    public init(v: Int64) { this.v = v }
    public operator func ==(that: P6): Bool { return v == that.v }
    public operator func !=(that: P6): Bool { return v != that.v }
    public operator func <(that: P6): Bool { return v < that.v }
    public operator func >(that: P6): Bool { return v > that.v }
    public operator func <=(that: P6): Bool { return v <= that.v }
    public operator func >=(that: P6): Bool { return v >= that.v }
}

struct Tick <: Countable<Tick> & Comparable<Tick> {
    let v: Int64
    public init(v: Int64) { this.v = v }
    public func next(right: Int64): Tick { return Tick(v + right) }
    public func position(): Int64 { return v }
    public func compare(that: Tick): Ordering {
        if (v < that.v) { return Ordering.LT }
        if (v > that.v) { return Ordering.GT }
        return Ordering.EQ
    }
}

class Bag <: Collection<Int64> {
    let items: Array<Int64>
    public init(items: Array<Int64>) { this.items = items }
    public prop size: Int64 { get() { return items.size } }
    public func isEmpty(): Bool { return items.size == 0 }
    public func toArray(): Array<Int64> { return items }
    public func iterator(): Iterator<Int64> { return items.iterator() }
}

struct CP <: Copyable {
    let v: Int64
    public init(v: Int64) { this.v = v }
}
func dupCP<T>(x: T): T where T <: Copyable {
    return x
}

func probeS(body: () -> Unit): String {
    try {
        body()
        return "NO-THROW"
    } catch (e: Exception) {
        return "THROW ${e.toString()}"
    } catch (e: Error) {
        return "ERROR ${e.toString()}"
    }
}

@Test
class TestInterfaceGranular {
    @TestCase
    func comparisonSixPack(): Unit {
        let p1 = P6(1)
        let p2 = P6(2)
        @Expect(p1 == P6(1) && !(p1 == p2), true)
        @Expect(p1 != p2 && !(p1 != P6(1)), true)
        @Expect(p1 < p2, true)
        @Expect(p2 > p1, true)
        @Expect(p1 <= p2 && p1 <= P6(1), true)
        @Expect(p2 >= p1 && p2 >= p2, true)
    }

    @TestCase
    func countableDirect(): Unit {
        let t = Tick(10)
        @Expect(t.next(3).position(), 13)
        @Expect(t.position(), 10)
    }

    @TestCase
    func collectionImpl(): Unit {
        let bag = Bag([1, 2, 3])
        @Expect(bag.size, 3)
        @Expect(bag.isEmpty(), false)
        @Expect(Bag([]).isEmpty(), true)
        @Expect(bag.toArray().size == 3 && bag.toArray()[2] == 3, true)
        var s = 0
        for (x in bag) { s += x }
        @Expect(s, 6)
        func sizeOf<T>(c: Collection<T>): Int64 { return c.size }
        @Expect(sizeOf<Int64>(bag), 3)
    }

    @TestCase
    func copyableConstraint(): Unit {
        let cp = CP(9)
        @Expect(dupCP<CP>(cp).v, 9)
    }

    @TestCase
    func mulDuration(): Unit {
        @Expect((3 * Duration.second).toSeconds(), 3)
        @Expect((2.5 * Duration.second).toMilliseconds(), 2500)
    }

    @TestCase
    func rangeIteratorIdentity(): Unit {
        let it = (1..=3).iterator()
        var castOk = false
        var nextOk = false
        match (it as RangeIterator<Int64>) {
            case Some(ri) =>
                castOk = true
                nextOk = ri.next().getOrThrow() == 1
            case None => ()
        }
        @Expect(castOk, true)
        @Expect(nextOk, true)
        @Expect((0..0).iterator().next() == None<Int64>, true)
        @Expect(probeS({ => let _ = P6(0) == P6(0) }), "NO-THROW")
    }
}
