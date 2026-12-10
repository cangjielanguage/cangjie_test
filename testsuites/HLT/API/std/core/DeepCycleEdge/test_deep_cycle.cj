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

func tryToString(x: Any): String {
    try {
        match (x as ToString) {
            case Some(t) =>
                let s = t.toString()
                return "OK len=${s.size}"
            case None => return "NOT-ToString"
        }
    } catch (e: StackOverflowError) {
        return "SOE(catchable)"
    } catch (e: Error) {
        return "ERROR ${e.toString()}"
    } catch (e: Exception) {
        return "EXC ${e.toString()}"
    }
}

@Test
class TestDeepCycle {
    @TestCase
    func gateListI64(): Unit {
        let li = ArrayList<Int64>()
        li.add(1)
        @Expect(tryToString(li).startsWith("OK"), true)
    }

    @TestCase
    func gateListAny(): Unit {
        let la = ArrayList<Any>()
        la.add(1)
        @Expect(tryToString(la), "NOT-ToString")
    }

    @TestCase
    func gateArray(): Unit {
        let ai: Array<Int64> = [1, 2]
        let aa = Array<Any>(1, repeat: 0)
        @Expect(tryToString(ai).startsWith("OK"), true)
        @Expect(tryToString(aa), "NOT-ToString")
    }

    @TestCase
    func gateMapSet(): Unit {
        let hm = HashMap<Int64, Int64>()
        hm.add(1, 1)
        let hs = HashSet<String>()
        hs.add("x")
        let ts = TreeSet<Int64>()
        ts.add(1)
        @Expect(tryToString(hm).startsWith("OK"), true)
        @Expect(tryToString(hs).startsWith("OK"), true)
        @Expect(tryToString(ts).startsWith("OK"), true)
    }

    @TestCase
    func selfRefList(): Unit {
        let c1 = ArrayList<Any>()
        c1.add(1)
        c1.add(c1)
        @Expect(tryToString(c1), "NOT-ToString")
    }

    @TestCase
    func selfRefArray(): Unit {
        let c2 = Array<Any>(1, repeat: 0)
        c2[0] = c2
        @Expect(tryToString(c2), "NOT-ToString")
    }

    @TestCase
    func mutualRefLists(): Unit {
        let m1 = ArrayList<Any>()
        let m2 = ArrayList<Any>()
        m1.add(m2)
        m2.add(m1)
        @Expect(tryToString(m1), "NOT-ToString")
    }

    @TestCase
    func typedNesting(): Unit {
        let l1 = ArrayList<Int64>()
        l1.add(42)
        let l2 = ArrayList<ArrayList<Int64>>()
        l2.add(l1)
        let l3 = ArrayList<ArrayList<ArrayList<Int64>>>()
        l3.add(l2)
        var c3 = ""
        match (l3 as ToString) {
            case Some(t) => c3 = t.toString()
            case None => c3 = "NOT-ToString"
        }
        @Expect(c3, "[[[42]]]")
    }

    @TestCase
    func causedByDeepChain(): Unit {
        var cur = Exception("root")
        for (i in 0..1000) {
            let next = Exception("e${i}")
            next.causedBy = cur
            cur = next
        }
        var walk = 0
        var w: ?Exception = cur.causedBy
        while (let Some(ex) <- w) {
            walk += 1
            w = ex.causedBy
            if (walk > 2000) { break }
        }
        @Expect(cur.toString(), "Exception: e999")
        @Expect(walk, 1000)
    }
}
