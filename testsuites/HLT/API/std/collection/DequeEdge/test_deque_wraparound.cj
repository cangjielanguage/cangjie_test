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
class TestDequeWraparound {
    @TestCase
    func initialCapacity(): Unit {
        let d = ArrayDeque<Int64>()
        @Expect(d.capacity, 8)
    }

    @TestCase
    func wrapThenArrayIteratorFirstLast(): Unit {
        let d = ArrayDeque<Int64>()
        for (i in 0..8) {
            d.addLast(i)
        }
        for (n in 0..4) {
            let _ = d.removeFirst()
        }
        for (i in 10..14) {
            d.addLast(i)
        }
        @Expect(d.toArray(), [4, 5, 6, 7, 10, 11, 12, 13])
        var cnt = 0
        for (v in d) {
            let _ = v
            cnt += 1
        }
        @Expect(cnt, 8)
        @Expect(d.first.getOrThrow(), 4)
        @Expect(d.last.getOrThrow(), 13)
    }

    @TestCase
    func growAfterWrapKeepsOrder(): Unit {
        let d = ArrayDeque<Int64>()
        for (i in 0..8) {
            d.addLast(i)
        }
        for (n in 0..4) {
            let _ = d.removeFirst()
        }
        for (i in 10..14) {
            d.addLast(i)
        }
        for (i in 20..40) {
            d.addLast(i)
        }
        @Expect(d.size, 28)
        let arr = d.toArray()
        let base = [4, 5, 6, 7, 10, 11, 12, 13]
        var ok = true
        for (idx in 0..8) {
            if (arr[idx] != base[idx]) {
                ok = false
            }
        }
        for (idx in 8..28) {
            if (arr[idx] != idx + 12) {
                ok = false
            }
        }
        @Expect(ok, true)
    }

    @TestCase
    func addFirstWrapBuildThenDrainTail(): Unit {
        let d2 = ArrayDeque<Int64>()
        for (i in 0..2500) {
            d2.addFirst(i)
        }
        @Expect(d2.size, 2500)
        @Expect(d2.first.getOrThrow(), 2499)
        @Expect(d2.last.getOrThrow(), 0)
        var drainOk = true
        var expect = 0
        while (!d2.isEmpty()) {
            let got = d2.removeLast()
            if (got.getOrThrow() != expect) {
                drainOk = false
            }
            expect += 1
        }
        @Expect(drainOk && expect == 2500, true)
        d2.addLast(7)
        @Expect(d2.size == 1 && d2.first.getOrThrow() == 7, true)
    }

    @TestCase
    func addFirstWrapHeadSide(): Unit {
        let d3 = ArrayDeque<Int64>()
        for (i in 0..8) {
            d3.addFirst(i)
        }
        for (n in 0..4) {
            let _ = d3.removeLast()
        }
        for (i in 10..14) {
            d3.addFirst(i)
        }
        @Expect(d3.toArray(), [13, 12, 11, 10, 7, 6, 5, 4])
    }

    @TestCase
    func arrayQueueFifoInterleaveAndWrap(): Unit {
        let q = ArrayQueue<Int64>()
        var qok = true
        for (i in 0..1000) {
            q.add(i)
            if (i % 2 == 0) {
                let got = q.remove()
                if (got.getOrThrow() != i / 2) {
                    qok = false
                }
            }
        }
        @Expect(qok && q.size == 500, true)
        while (!q.isEmpty()) {
            let _ = q.remove()
        }
        @Expect(q.remove().isNone(), true)
        @Expect(q.peek().isNone(), true)
        let q2 = ArrayQueue<Int64>(4)
        for (i in 0..4) {
            q2.add(i)
        }
        for (n in 0..2) {
            let _ = q2.remove()
        }
        for (i in 10..12) {
            q2.add(i)
        }
        @Expect(q2.toArray(), [2, 3, 10, 11])
    }

    @TestCase
    func arrayStackLifoDrain(): Unit {
        let st = ArrayStack<Int64>()
        for (i in 0..1000) {
            st.add(i)
        }
        var lok = true
        var i = 999
        while (i >= 0) {
            let got = st.remove()
            if (got.getOrThrow() != i) {
                lok = false
            }
            i -= 1
        }
        @Expect(lok && st.isEmpty(), true)
        @Expect(st.remove().isNone(), true)
        @Expect(st.peek().isNone(), true)
    }

    @TestCase
    func dequeIteratorCmeAfterAdd(): Unit {
        let d4 = ArrayDeque<Int64>()
        d4.addLast(1)
        d4.addLast(2)
        let it = d4.iterator()
        let _ = it.next()
        d4.addLast(3)
        var threw = false
        try {
            let _ = it.next()
        } catch (e: ConcurrentModificationException) {
            threw = true
        }
        @Assert(threw)
    }

    @TestCase
    func arrayQueueIteratorCmeAfterAdd(): Unit {
        let q3 = ArrayQueue<Int64>()
        q3.add(1)
        q3.add(2)
        let itq = q3.iterator()
        let _ = itq.next()
        q3.add(3)
        var threw = false
        try {
            let _ = itq.next()
        } catch (e: ConcurrentModificationException) {
            threw = true
        }
        @Assert(threw)
    }

    @TestCase
    func arrayStackIteratorCmeAfterAdd(): Unit {
        let s3 = ArrayStack<Int64>()
        s3.add(1)
        s3.add(2)
        let its = s3.iterator()
        let _ = its.next()
        s3.add(3)
        var threw = false
        try {
            let _ = its.next()
        } catch (e: ConcurrentModificationException) {
            threw = true
        }
        @Assert(threw)
    }
}
