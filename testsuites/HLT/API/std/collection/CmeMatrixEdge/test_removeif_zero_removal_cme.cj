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

@Test
class TestRemoveIfZeroRemovalCme {
    @TestCase
    func arrayListRemoveIfZeroRemovalIteratorHealthy(): Unit {
        let al = ArrayList<Int64>()
        for (i in 0..8) { al.add(i) }
        let it = al.iterator()
        let _ = it.next()
        al.removeIf { x => false }
        var threw = false
        try {
            let _ = it.next()
        } catch (e: Exception) {
            threw = true
        }
        @Expect(threw, false)
    }

    @TestCase
    func linkedListRemoveIfZeroRemovalIteratorHealthy(): Unit {
        let ll = LinkedList<Int64>()
        for (i in 0..8) { ll.addLast(i) }
        let it = ll.iterator()
        let _ = it.next()
        ll.removeIf { x => false }
        var threw = false
        try {
            let _ = it.next()
        } catch (e: Exception) {
            threw = true
        }
        @Expect(threw, false)
    }

    @TestCase
    func hashMapRemoveIfZeroRemovalIteratorHealthy(): Unit {
        let hm = HashMap<Int64, Int64>()
        for (i in 0..8) { hm.add(i, i * 10) }
        let it = hm.iterator()
        let _ = it.next()
        hm.removeIf { k, v => false }
        var threw = false
        try {
            let _ = it.next()
        } catch (e: Exception) {
            threw = true
        }
        @Expect(threw, false)
    }

    @TestCase
    func removeIfZeroRemovalKeepsContent(): Unit {
        let al = ArrayList<Int64>([1, 2, 3])
        al.removeIf { x => false }
        @Expect(al.size, 3)
        @Expect(al[0], 1)
        @Expect(al[2], 3)
    }
}
