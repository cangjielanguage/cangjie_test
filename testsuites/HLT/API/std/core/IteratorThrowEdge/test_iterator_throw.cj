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

class FlaggingIter <: Iterator<Int64> {
    var n = 0
    var threw = false
    public func next(): Option<Int64> {
        n += 1
        if (n == 3 && !threw) {
            threw = true
            throw IllegalStateException("iter boom@3")
        }
        if (n <= 6) { return Some(n * 10) }
        return None
    }
}

class BoomAt30 {
    func f(x: Int64): Int64 {
        if (x == 30) { throw IllegalStateException("lambda boom@30") }
        return x + 1
    }
}

class Seen {
    var v = 0
}

@Test
class TestIteratorThrow {
    @TestCase
    func mapThrowUnderlyingUntouched(): Unit {
        let arr: ArrayList<Int64> = ArrayList<Int64>()
        for (i in 1..6) { arr.add(i * 10) }
        let mapped = arr.iterator().map<Int64>({ x => BoomAt30().f(x) })
        var r1 = ""
        var threw = false
        try {
            while (let Some(v) <- mapped.next()) { r1 += "${v}," }
        } catch (e: IllegalStateException) {
            threw = true
        }
        @Expect(threw, true)
        @Expect(r1, "11,21,")
        @Expect(arr.size, 5)
        @Expect(arr[0], 10)
        try {
            while (let Some(_) <- mapped.next()) { }
        } catch (e: IllegalStateException) { }
    }

    @TestCase
    func resumeAfterThrow(): Unit {
        let arr: ArrayList<Int64> = ArrayList<Int64>()
        for (i in 1..6) { arr.add(i * 10) }
        let mapped = arr.iterator().map<Int64>({ x => BoomAt30().f(x) })
        try {
            while (let Some(_) <- mapped.next()) { }
        } catch (e: IllegalStateException) { }
        var r3 = ""
        var threwAgain = false
        try {
            while (let Some(v) <- mapped.next()) { r3 += "${v}," }
        } catch (e: IllegalStateException) {
            threwAgain = true
        }
        @Expect(threwAgain, false)
        @Expect(r3, "41,51,")
    }

    @TestCase
    func wrapperPierceAndResume(): Unit {
        let wrapped = FlaggingIter().map<Int64>({ x => x + 1 }).skip(1).take(10)
        var got = 0
        var threw = false
        try {
            while (let Some(_) <- wrapped.next()) { got += 1 }
        } catch (e: IllegalStateException) {
            threw = true
        }
        @Expect(threw, true)
        @Expect(got, 1)
        var after = ""
        try {
            match (wrapped.next()) {
                case Some(v) => after = "Some(${v})"
                case None => after = "None"
            }
        } catch (e: IllegalStateException) {
            after = "THROW"
        }
        @Expect(after, "Some(41)")
    }

    @TestCase
    func aggregatesPropagate(): Unit {
        let arr: ArrayList<Int64> = ArrayList<Int64>()
        for (i in 1..6) { arr.add(i * 10) }
        var dThrew = false
        try {
            let _ = arr.iterator().fold<Int64>(0, { acc, x => acc + BoomAt30().f(x) })
        } catch (e: IllegalStateException) {
            dThrew = true
        }
        var d2Threw = false
        try {
            let _ = arr.iterator().filter({ x => if (x == 30) { throw IllegalStateException("filter boom") }; x > 10 }).count()
        } catch (e: IllegalStateException) {
            d2Threw = true
        }
        let seen = Seen()
        var d3Threw = false
        try {
            arr.forEach({ x => seen.v += 1; if (x == 30) { throw IllegalStateException("fe boom") } })
        } catch (e: IllegalStateException) {
            d3Threw = true
        }
        @Expect(dThrew, true)
        @Expect(d2Threw, true)
        @Expect(d3Threw, true)
        @Expect(arr.size, 5)
        @Expect(arr[0], 10)
        @Expect(seen.v, 3)
    }
}
