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

func evensOnly(x: Int64): Option<Int64> {
    if (x % 2 == 0) {
        return Some(x)
    }
    return Option<Int64>.None
}

@Test
class TestArrayListBoundOps {
    @TestCase
    func addAtHeadAndTail(): Unit {
        let a = ArrayList<Int64>([1, 2, 3])
        a.add(0, at: 0)
        a.add(4, at: a.size)
        @Expect(a, ArrayList<Int64>([0, 1, 2, 3, 4]))
    }

    @TestCase
    func addAtBeyondThrows(): Unit {
        let a = ArrayList<Int64>([0, 1, 2, 3, 4])
        let e = @AssertThrows[IndexOutOfBoundsException](a.add(9, at: 6))
        @Expect(e.message.contains("expected 0 to '5'"), true)
    }

    @TestCase
    func removeAtHeadAndTail(): Unit {
        let a = ArrayList<Int64>([0, 1, 2, 3, 4])
        let r0 = a.remove(at: 0)
        @Expect(r0, 0)
        @Expect(a, ArrayList<Int64>([1, 2, 3, 4]))
        let rTail = a.remove(at: a.size - 1)
        @Expect(rTail, 4)
        @Expect(a.size, 3)
    }

    @TestCase
    func removeAtBeyondThrows(): Unit {
        let a = ArrayList<Int64>([1, 2, 3])
        let e = @AssertThrows[IndexOutOfBoundsException](a.remove(at: 99))
        @Expect(e.message.contains("size is '3'"), true)
    }

    @TestCase
    func getBeyondReturnsNone(): Unit {
        let a = ArrayList<Int64>([1, 2, 3])
        @Expect(a.get(3).isNone(), true)
    }

    @TestCase
    func subscriptReadBeyondThrows(): Unit {
        let a = ArrayList<Int64>([1, 2, 3])
        let e = @AssertThrows[IndexOutOfBoundsException](a[3])
        @Expect(e.message.contains("size is '3'"), true)
    }

    @TestCase
    func subscriptWriteBeyondBoundMessage(): Unit {
        let a = ArrayList<Int64>([1, 2, 3])
        var threw = false
        var msg = ""
        try {
            a[3] = 9
        } catch (e: IndexOutOfBoundsException) {
            threw = true
            msg = e.message
        }
        @Assert(threw)
        @Expect(msg.contains("expected 0 to '2'"), true)
    }

    @TestCase
    func intersperseEmptyReturnsEmptyList(): Unit {
        let e = ArrayList<Int64>()
        let r = e.intersperse(99)
        @Expect(r.size, 0)
        @Expect(r, ArrayList<Int64>([]))
    }

    @TestCase
    func intersperseSingleAndMulti(): Unit {
        let one = ArrayList<Int64>([7])
        @Expect(one.intersperse(0), ArrayList<Int64>([7]))
        let three = ArrayList<Int64>([1, 2, 3])
        @Expect(three.intersperse(0), ArrayList<Int64>([1, 0, 2, 0, 3]))
    }

    @TestCase
    func intersperseNonEmptyAfterReserveClean(): Unit {
        let capList = ArrayList<Int64>([1, 2, 3])
        capList.reserve(20)
        @Expect(capList.intersperse(0).size, 5)
    }

    @TestCase
    func filterMapAndFlatMap(): Unit {
        let three = ArrayList<Int64>([1, 2, 3])
        @Expect(three.filterMap(evensOnly), ArrayList<Int64>([2]))
        let fmm = three.flatMap {
            x => ArrayList<Int64>([x, x])
        }
        @Expect(fmm, ArrayList<Int64>([1, 1, 2, 2, 3, 3]))
    }

    @TestCase
    func zipMethodShorterOtherWins(): Unit {
        let three = ArrayList<Int64>([1, 2, 3])
        let z = three.zip(ArrayList<Int64>([10, 20]))
        @Expect(z.size, 2)
        let (zk, zv) = z[0]
        @Expect(zk, 1)
        @Expect(zv, 10)
    }

    @TestCase
    func enumeratePairs(): Unit {
        let three = ArrayList<Int64>([1, 2, 3])
        let en = three.enumerate()
        @Expect(en.size, 3)
        let (ei, ev) = en[1]
        @Expect(ei, 1)
        @Expect(ev, 2)
    }

    @TestCase
    func skipTakeStepBoundaries(): Unit {
        let three = ArrayList<Int64>([1, 2, 3])
        @Expect(three.skip(3), ArrayList<Int64>([]))
        @Expect(three.skip(9), ArrayList<Int64>([]))
        @Expect(three.take(0), ArrayList<Int64>([]))
        @Expect(three.take(9), ArrayList<Int64>([1, 2, 3]))
        @Expect(three.step(1), ArrayList<Int64>([1, 2, 3]))
        @Expect(three.step(3), ArrayList<Int64>([1]))
        @Expect(three.step(9), ArrayList<Int64>([1]))
    }

    @TestCase
    func reverseEmptyAndSingle(): Unit {
        let r = ArrayList<Int64>([1])
        r.reverse()
        @Expect(r, ArrayList<Int64>([1]))
        let r2 = ArrayList<Int64>()
        r2.reverse()
        @Expect(r2.isEmpty(), true)
    }

    @TestCase
    func removeIfEven(): Unit {
        let ri = ArrayList<Int64>([1, 2, 3, 4, 5, 6])
        ri.removeIf {
            x => x % 2 == 0
        }
        @Expect(ri, ArrayList<Int64>([1, 3, 5]))
    }

    @TestCase
    func clearThenReuse(): Unit {
        let cl = ArrayList<Int64>([1, 2, 3])
        cl.clear()
        cl.add(9)
        @Expect(cl, ArrayList<Int64>([9]))
    }

    @TestCase
    func addAllSelfSafe(): Unit {
        let selfp = ArrayList<Int64>([1, 2, 3])
        selfp.add(all: selfp)
        @Expect(selfp, ArrayList<Int64>([1, 2, 3, 1, 2, 3]))
    }
}
