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

func walkBounded(l: LinkedList<Int64>, cap: Int64): String {
    var cnt = 0
    var out = ""
    var exploded = false
    try {
        let it = l.iterator()
        while (cnt < cap) {
            let nxt = it.next()
            if (let Some(v) <- nxt) {
                out = out + "${v},"
                cnt += 1
            } else {
                return "size-consistent cnt=${cnt} [${out}]"
            }
        }
        exploded = true
    } catch (e: Exception) {
        return "THROW cnt=${cnt} ${e.toString()}"
    }
    if (exploded) {
        return "EXCEEDED cap=${cap} [${out}]"
    }
    return "size-consistent cnt=${cnt} [${out}]"
}

@Test
class TestLinkedListCrossNode {
    @TestCase
    func crossListAddBeforeRejected(): Unit {
        let la = LinkedList<Int64>()
        la.addLast(1)
        la.addLast(2)
        la.addLast(3)
        let lb = LinkedList<Int64>()
        lb.addLast(10)
        lb.addLast(20)
        let na = la.firstNode.getOrThrow()
        var msg = ""
        try {
            let _ = lb.addBefore(na, 99)
        } catch (e: IllegalArgumentException) {
            msg = e.toString()
        }
        @Expect(msg.contains("not a member"), true)
        @Expect(walkBounded(la, 6), "size-consistent cnt=3 [1,2,3,]")
        @Expect(walkBounded(lb, 6), "size-consistent cnt=2 [10,20,]")
    }

    @TestCase
    func crossListAddAfterRejected(): Unit {
        let la2 = LinkedList<Int64>()
        la2.addLast(1)
        la2.addLast(2)
        la2.addLast(3)
        let lb2 = LinkedList<Int64>()
        lb2.addLast(10)
        lb2.addLast(20)
        let na2 = la2.firstNode.getOrThrow()
        var msg = ""
        try {
            let _ = lb2.addAfter(na2, 99)
        } catch (e: IllegalArgumentException) {
            msg = e.toString()
        }
        @Expect(msg.contains("not a member"), true)
        @Expect(walkBounded(la2, 6).contains("cnt=3"), true)
        @Expect(walkBounded(lb2, 6).contains("cnt=2"), true)
    }

    @TestCase
    func crossListRemoveRejected(): Unit {
        let la3 = LinkedList<Int64>()
        la3.addLast(1)
        la3.addLast(2)
        la3.addLast(3)
        let lb3 = LinkedList<Int64>()
        lb3.addLast(10)
        lb3.addLast(20)
        let na3 = la3.firstNode.getOrThrow()
        var msg = ""
        try {
            let _ = lb3.remove(na3)
        } catch (e: IllegalArgumentException) {
            msg = e.toString()
        }
        @Expect(msg.contains("not a member"), true)
        @Expect(walkBounded(la3, 6).contains("cnt=3"), true)
        @Expect(walkBounded(lb3, 6).contains("cnt=2"), true)
    }

    @TestCase
    func crossListSplitOffRejected(): Unit {
        let la4 = LinkedList<Int64>()
        la4.addLast(1)
        la4.addLast(2)
        la4.addLast(3)
        let lb4 = LinkedList<Int64>()
        lb4.addLast(10)
        lb4.addLast(20)
        let mid4 = la4.nodeAt(1).getOrThrow()
        var msg = ""
        try {
            let _ = lb4.splitOff(mid4)
        } catch (e: IllegalArgumentException) {
            msg = e.toString()
        }
        @Expect(msg.contains("not a member"), true)
        @Expect(walkBounded(la4, 6).contains("cnt=3"), true)
        @Expect(walkBounded(lb4, 6).contains("cnt=2"), true)
    }

    @TestCase
    func removedNodeAccessThrowsState(): Unit {
        let l5 = LinkedList<Int64>()
        let n1 = l5.addLast(1)
        let n2 = l5.addLast(2)
        let _ = l5.remove(n1)
        var threw = false
        try {
            let _ = n1.next
        } catch (e: IllegalStateException) {
            threw = true
        }
        @Expect(threw, true)
        threw = false
        try {
            let _ = n1.prev
        } catch (e: IllegalStateException) {
            threw = true
        }
        @Expect(threw, true)
        threw = false
        try {
            let _ = n1.value
        } catch (e: IllegalStateException) {
            threw = true
        }
        @Expect(threw, true)
        @Expect(walkBounded(l5, 5), "size-consistent cnt=1 [2,]")
        @Expect(n2.prev.isSome(), false)
    }

    @TestCase
    func addBeforeFirstNodeEqualsAddFirst(): Unit {
        let e1 = LinkedList<Int64>()
        e1.addLast(2)
        e1.addLast(3)
        let _ = e1.addBefore(e1.firstNode.getOrThrow(), 1)
        let e2 = LinkedList<Int64>()
        e2.addLast(2)
        e2.addLast(3)
        let _ = e2.addFirst(1)
        @Expect(e1.toArray(), e2.toArray())
        @Expect(e1.size, 3)
    }

    @TestCase
    func addAfterLastNodeEqualsAddLast(): Unit {
        let e3 = LinkedList<Int64>()
        e3.addLast(1)
        e3.addLast(2)
        let _ = e3.addAfter(e3.lastNode.getOrThrow(), 3)
        let e4 = LinkedList<Int64>()
        e4.addLast(1)
        e4.addLast(2)
        let _ = e4.addLast(3)
        @Expect(e3.toArray(), e4.toArray())
    }

    @TestCase
    func iteratorCmeAfterAddFirst(): Unit {
        let i1 = LinkedList<Int64>()
        i1.addLast(1)
        i1.addLast(2)
        let it5 = i1.iterator()
        let _ = it5.next()
        let _ = i1.addFirst(0)
        var threw = false
        try {
            let _ = it5.next()
        } catch (e: ConcurrentModificationException) {
            threw = true
        }
        @Assert(threw)
    }

    @TestCase
    func forwardCmeAfterRemoveMark(): Unit {
        let f1 = LinkedList<Int64>()
        let mk = f1.addLast(1)
        f1.addLast(2)
        f1.addLast(3)
        let fit = f1.forward(mk)
        let _ = fit.next()
        let _ = f1.remove(mk)
        var threw = false
        try {
            let _ = fit.next()
        } catch (e: ConcurrentModificationException) {
            threw = true
        }
        @Assert(threw)
    }

    @TestCase
    func backwardCmeAfterRemoveMark(): Unit {
        let f2 = LinkedList<Int64>()
        let mk2 = f2.addLast(1)
        f2.addLast(2)
        f2.addLast(3)
        let bit = f2.backward(mk2)
        let _ = bit.next()
        let _ = f2.remove(mk2)
        var threw = false
        try {
            let _ = bit.next()
        } catch (e: ConcurrentModificationException) {
            threw = true
        }
        @Assert(threw)
    }

    @TestCase
    func reverseKeepsNodeOrder(): Unit {
        let rv = LinkedList<Int64>()
        rv.addLast(1)
        rv.addLast(2)
        rv.addLast(3)
        rv.reverse()
        @Expect(rv.toArray(), [3, 2, 1])
        @Expect(rv.firstNode.getOrThrow().value, 3)
        @Expect(rv.lastNode.getOrThrow().value, 1)
    }

    @TestCase
    func splitOffChainCorrect(): Unit {
        let so = LinkedList<Int64>()
        for (i in 0..6) {
            so.addLast(i)
        }
        let mid = so.nodeAt(2).getOrThrow()
        let tail = so.splitOff(mid)
        @Expect(walkBounded(so, 9), "size-consistent cnt=2 [0,1,]")
        @Expect(walkBounded(tail, 9), "size-consistent cnt=4 [2,3,4,5,]")
        let mid2 = so.nodeAt(1).getOrThrow()
        let tail2 = so.splitOff(mid2)
        @Expect(walkBounded(so, 9), "size-consistent cnt=1 [0,]")
        @Expect(walkBounded(tail2, 9), "size-consistent cnt=1 [1,]")
        @Expect(tail.toArray(), [2, 3, 4, 5])
        @Expect(tail2.toArray(), [1])
    }
}
