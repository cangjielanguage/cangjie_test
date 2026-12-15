/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt --experimental --enable-local-mode -o %output %f --mock=off %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args

import std.collection.*
import std.unittest.*
import std.unittest.common.*
import std.unittest.testmacro.*

// exclave HOF helpers: dupArr repeats the element into a fresh local array,
// keepOdd10 keeps odd elements scaled by ten
exclave func dupArr(x: Int64 @local!): Array<Int64> @local! {
    Array<Int64>(2, repeat: x) @local!
}

exclave func keepOdd10(x: Int64 @local!): Option<Int64> @local! {
    if (x % 2 == 1) { Some(x * 10) } else { None<Int64> }
}

@Test
class Test_TC_LMAPI_ARRAY_HOF {
    // repeat, map and step preserve element math over the local array
    @TestCase
    func repeatMapStep(): Unit {
        let a: Array<Int64> @local! = Array<Int64>(4, {i => i}) @local!
        let rep = a.repeat(2)
        @Expect(rep.size, 8)
        @Expect(rep[4], 0)
        let m = a.map({x => x * 3})
        @Expect(m[3], 9)
        let st = a.step(2)
        @Expect(st.size, 2)
        @Expect(st[1], 2)
    }

    // take, skip and filter cut the sequence from both ends
    @TestCase
    func takeSkipFilter(): Unit {
        let a: Array<Int64> @local! = Array<Int64>(4, {i => i}) @local!
        let tk = a.take(2)
        @Expect(tk.size, 2)
        let sk = a.skip(2)
        @Expect(sk.size, 2)
        @Expect(sk[0], 2)
        let f = a.filter({x => x % 2 == 0})
        @Expect(f.size, 2)
    }

    // flatMap and filterMap drive exclave helpers over the local array
    @TestCase
    func flatMapFilterMap(): Unit {
        let a: Array<Int64> @local! = Array<Int64>(4, {i => i}) @local!
        let fm = a.flatMap(dupArr)
        @Expect(fm.size, 8)
        @Expect(fm[1] == 0 && fm[3] == 1)
        let fm2 = a.filterMap(keepOdd10)
        @Expect(fm2.size, 2)
        @Expect(fm2[0], 10)
    }

    // intersperse interleaves and fold collapses to the sum
    @TestCase
    func intersperseFold(): Unit {
        let a: Array<Int64> @local! = Array<Int64>(4, {i => i}) @local!
        let it2 = a.intersperse(99)
        @Expect(it2.size, 7)
        @Expect(it2[1], 99)
        let total = a.fold(0, {acc, x => acc + x})
        @Expect(total, 6)
    }

    // forEach executes the body for every element; the sink stays plain so
    // the lambda captures no local-mode value
    @TestCase
    func forEachExecutesBody(): Unit {
        let a: Array<Int64> @local! = Array<Int64>(4, {i => i}) @local!
        let sink = ArrayList<Int64>()
        a.forEach({x => if (x == 3) { sink.add(x) }})
        @Expect(sink.size, 1)
        @Expect(sink[0], 3)
    }
}
