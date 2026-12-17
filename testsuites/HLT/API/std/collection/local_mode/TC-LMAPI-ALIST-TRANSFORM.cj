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

// exclave HOF helpers: dupList repeats the element into a fresh local list,
// keepOdd10 keeps odd elements scaled by ten
exclave func dupList(x: Int64 @local!): ArrayList<Int64> @local! {
    let one: ArrayList<Int64> @local! = ArrayList<Int64>() @local!
    one.add(x)
    one.add(x)
    one
}

exclave func keepOdd10(x: Int64 @local!): Option<Int64> @local! {
    if (x % 2 == 1) { Some(x * 10) } else { None<Int64> }
}

@Test
class Test_TC_LMAPI_ALIST_TRANSFORM {
    // map, filter, take, skip, step and slice cut and project the sequence
    @TestCase
    func mapFilterTakeSkip(): Unit {
        let list: ArrayList<Int64> @local! =
            ArrayList<Int64>(4, { i: Int64 => i }) @local!
        let m = list.map({x => x * 3})
        @Expect(m[3], 9)
        let f = list.filter({x => x % 2 == 0})
        @Expect(f.size, 2)
        let tk = list.take(2)
        @Expect(tk.size, 2)
        let sk = list.skip(2)
        @Expect(sk[0], 2)
        let st = list.step(2)
        @Expect(st.size == 2 && st[1] == 2)
        let sl = list.slice(1..3)
        @Expect(sl.size, 2)
    }

    // flatMap and filterMap drive exclave helpers over the local list
    @TestCase
    func flatMapAndFilterMap(): Unit {
        let list: ArrayList<Int64> @local! =
            ArrayList<Int64>(4, { i: Int64 => i }) @local!
        let fm = list.flatMap(dupList)
        @Expect(fm.size == 8 && fm[3] == 1)
        let fm2 = list.filterMap(keepOdd10)
        @Expect(fm2.size == 2 && fm2[0] == 10)
    }

    // intersperse interleaves, reverse isolates, fold and reduce collapse
    @TestCase
    func intersperseReverseFoldReduce(): Unit {
        let list: ArrayList<Int64> @local! =
            ArrayList<Int64>(4, { i: Int64 => i }) @local!
        let it = list.intersperse(99)
        @Expect(it.size == 7 && it[1] == 99)
        let r = list.clone()
        r.reverse()
        @Expect(r[0] == 3 && list[0] == 0)
        let folded = list.fold(0, {acc, x => acc + x})
        @Expect(folded, 6)
        let mx = list.reduce({a, b => if (a > b) { a } else { b }})
        let mxv = match (mx) { case Some(x) => x; case None => -1 }
        @Expect(mxv, 3)
    }

    // the shared view supports the quantifier family
    @TestCase
    func sharedQuantifiers(): Unit {
        let list: ArrayList<Int64> @local! =
            ArrayList<Int64>(4, { i: Int64 => i }) @local!
        let sh: ArrayList<Int64> @local? = list
        @Expect(sh.all({x => x >= 0}), true)
        @Expect(sh.any({x => x == 2}))
        @Expect(sh.none({x => x > 10}), true)
    }
}
