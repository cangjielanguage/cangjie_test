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
class TestJdkHistoryShapes {
    @TestCase
    func arrayDequeMultiLevelWrapBidirectional(): Unit {
        let dq = ArrayDeque<Int64>()
        let oracle = ArrayList<Int64>()
        var counter = 0
        for (round in 0..50) {
            for (_i in 0..50) {
                counter += 1
                dq.addFirst(counter)
                oracle.add(counter, at: 0)
                counter += 1
                dq.addLast(counter)
                oracle.add(counter)
            }
            for (_i in 0..25) {
                let f = dq.removeFirst()
                let ef = oracle.remove(at: 0)
                @Expect(f.getOrThrow(), ef)
                let l = dq.removeLast()
                let el = oracle.remove(at: oracle.size - 1)
                @Expect(l.getOrThrow(), el)
            }
        }
        var cnt = 0
        var seqOk = true
        for (x in dq) {
            if (x != oracle[cnt]) { seqOk = false }
            cnt += 1
        }
        @Expect(dq.size, oracle.size)
        @Expect(cnt, oracle.size)
        @Expect(seqOk, true)
    }

    @TestCase
    func arrayDequeEmptyFullCycle100(): Unit {
        let dq = ArrayDeque<Int64>()
        for (round in 0..100) {
            for (i in 0..32) { dq.addLast(i + round * 1000) }
            for (i in 0..32) {
                @Expect(dq.removeFirst().getOrThrow(), i + round * 1000)
            }
            @Expect(dq.size, 0)
            dq.addLast(round * 1000)
            @Expect(dq.removeFirst().getOrThrow(), round * 1000)
            @Expect(dq.size, 0)
        }
    }

    @TestCase
    func arrayDequeIteratorAcrossWraps(): Unit {
        let dq = ArrayDeque<Int64>()
        let oracle = ArrayList<Int64>()
        var c3 = 0
        for (round in 0..20) {
            for (_i in 0..20) {
                c3 += 1
                dq.addFirst(c3)
                oracle.add(c3, at: 0)
                c3 += 1
                dq.addLast(c3)
                oracle.add(c3)
            }
            let _ = dq.removeFirst()
            let _ = oracle.remove(at: 0)
        }
        var iterCnt = 0
        var iterOk = true
        for (x in dq) {
            if (x != oracle[iterCnt]) { iterOk = false }
            iterCnt += 1
        }
        @Expect(iterCnt, oracle.size)
        @Expect(iterOk, true)
    }

    @TestCase
    func arrayListRemoveRangeNewIteratorExact(): Unit {
        let al = ArrayList<Int64>()
        for (i in 0..20) { al.add(i) }
        al.remove(5..15)
        var j = 0
        for (x in al) {
            @Expect(x, al[j])
            j += 1
        }
        @Expect(j, 10)
    }

    @TestCase
    func arrayListShiftPath100Rounds(): Unit {
        let al = ArrayList<Int64>()
        var c5 = 0
        for (round in 0..100) {
            for (_i in 0..10) { al.add(c5); c5 += 1 }
            for (_i in 0..9) { al.remove(at: 0) }
        }
        @Expect(al.size, 100)
        for (i in 0..100) {
            @Expect(al[i], 900 + i)
        }
    }
}
