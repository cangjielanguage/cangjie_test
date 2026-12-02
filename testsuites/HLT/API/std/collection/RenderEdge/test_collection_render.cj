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

class SubStr <: ToString {
    let v: Int64
    init(v: Int64) {
        this.v = v
    }
    public func toString(): String {
        if (v == 3) { return "中文🎉\t\"quote\"" }
        return "s${v}"
    }
}

@Test
class TestCollectionRender {
    @TestCase
    func nestedArrayListRenderTerminates(): Unit {
        let inner = ArrayList<Int64>([1, 2, 3])
        let outer = ArrayList<ArrayList<Int64>>()
        outer.add(inner)
        outer.add(ArrayList<Int64>())
        let s = outer.toString()
        @Expect(s == "[[1, 2, 3], []]", true)
    }

    @TestCase
    func mapOfListsRenderTerminates(): Unit {
        let hm = HashMap<String, ArrayList<Int64>>()
        hm.add("a", ArrayList<Int64>([1, 2]))
        hm.add("b", ArrayList<Int64>())
        let s = hm.toString()
        @Expect(s.startsWith("["), true)
        @Expect(s.endsWith("]"), true)
        @Expect(s.contains("a -> [1, 2]") || s.contains("[1, 2]"), true)
    }

    @TestCase
    func collectStringCjkEmojiPassthrough(): Unit {
        let strs = ArrayList<SubStr>()
        for (i in 1..5) { strs.add(SubStr(i)) }
        let cs = collectString<SubStr>(delimiter: ",")
        let s = cs(strs)
        @Expect(s, "s1,s2,中文🎉\t\"quote\",s4")
    }

    @TestCase
    func optionElementsRender(): Unit {
        let opts = ArrayList<Option<Int64>>()
        opts.add(None)
        opts.add(Some(7))
        let s = opts.toString()
        @Expect(s.contains("None"), true)
        @Expect(s.contains("Some(7)"), true)
    }

    @TestCase
    func threeLevelNestingRenderTerminates(): Unit {
        let l1 = ArrayList<Int64>([1])
        let l2 = ArrayList<ArrayList<Int64>>()
        l2.add(l1)
        let l3 = ArrayList<ArrayList<ArrayList<Int64>>>()
        l3.add(l2)
        let s = l3.toString()
        @Expect(s.contains("1"), true)
    }

    @TestCase
    func bigRenderLengthConsistent(): Unit {
        let big = ArrayList<Int64>()
        for (i in 0..1000) { big.add(i) }
        let s = big.toString()
        @Expect(s.size > 4000, true)
    }
}
