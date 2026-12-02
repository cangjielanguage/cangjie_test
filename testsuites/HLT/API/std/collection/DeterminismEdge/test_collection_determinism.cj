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

func dig(s: String): Int64 {
    var h: Int64 = 5381
    let bytes = s.toArray()
    for (b in bytes) {
        h = (h * 33 + Int64(b)) % 2147483647
    }
    return h
}

func buildDigests(): (Int64, Int64, Int64, Int64, Int64) {
    var s = 987654321
    let hm = HashMap<Int64, Int64>()
    let hs = HashSet<Int64>()
    let tm = TreeMap<Int64, Int64>()
    let al = ArrayList<Int64>()
    let ll = LinkedList<Int64>()
    for (i in 0..500) {
        s = (s * 48271) % 2147483647
        let k = s % 1000
        hm.add(k, s)
        hs.add(k)
        tm.add(k, s)
        al.add(k)
        ll.addLast(k)
    }
    let sbHm = StringBuilder()
    for (kv in hm) { sbHm.append("${kv[0]}:${kv[1]},") }
    let sbHs = StringBuilder()
    for (x in hs) { sbHs.append("${x},") }
    let sbTm = StringBuilder()
    for (kv in tm) { sbTm.append("${kv[0]}:${kv[1]},") }
    let sbAl = StringBuilder()
    for (x in al) { sbAl.append("${x},") }
    let sbLl = StringBuilder()
    for (x in ll) { sbLl.append("${x},") }
    return (dig(sbHm.toString()), dig(sbHs.toString()), dig(sbTm.toString()), dig(sbAl.toString()), dig(sbLl.toString()))
}

@Test
class TestCollectionDeterminism {
    @TestCase
    func repeatedBuildSameDigest(): Unit {
        let d1 = buildDigests()
        let d2 = buildDigests()
        @Expect(d1[0], d2[0])
        @Expect(d1[1], d2[1])
        @Expect(d1[2], d2[2])
        @Expect(d1[3], d2[3])
        @Expect(d1[4], d2[4])
    }

    @TestCase
    func hashIterationOrderSnapshotPin(): Unit {
        let d = buildDigests()
        @Expect(d[0], 2075149190)
        @Expect(d[1], 673162750)
    }

    @TestCase
    func orderedIterationOrderSnapshotPin(): Unit {
        let d = buildDigests()
        @Expect(d[2], 1870919280)
        @Expect(d[3], 1595094354)
        @Expect(d[4], 1595094354)
    }
}
