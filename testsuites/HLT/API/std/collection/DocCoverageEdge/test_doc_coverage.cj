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
class TestDocCoverage {
    @TestCase
    func arrayQueuePeekNonConsuming(): Unit {
        let aq = ArrayQueue<Int64>()
        @Expect(aq.peek().isNone(), true)
        aq.add(1)
        aq.add(2)
        @Expect(aq.peek().getOrThrow(), 1)
        @Expect(aq.size, 2)
    }

    @TestCase
    func arrayDequeFirstLastProps(): Unit {
        let dq = ArrayDeque<Int64>()
        @Expect(dq.first.isNone(), true)
        @Expect(dq.last.isNone(), true)
        dq.addLast(1)
        dq.addFirst(2)
        @Expect(dq.first.getOrThrow(), 2)
        @Expect(dq.last.getOrThrow(), 1)
        @Expect(dq.size, 2)
    }

    @TestCase
    func arrayStackPeekNonConsuming(): Unit {
        let ast = ArrayStack<Int64>()
        @Expect(ast.peek().isNone(), true)
        ast.add(1)
        ast.add(2)
        @Expect(ast.peek().getOrThrow(), 2)
        @Expect(ast.size, 2)
    }

    @TestCase
    func treeMapRemoveFirstLastOrdered(): Unit {
        let tm = TreeMap<Int64, Int64>()
        for (i in 0..5) { tm.add(i, i * 10) }
        let rf = tm.removeFirst()
        let rl = tm.removeLast()
        @Expect(rf.getOrThrow()[0], 0)
        @Expect(rf.getOrThrow()[1], 0)
        @Expect(rl.getOrThrow()[0], 4)
        @Expect(rl.getOrThrow()[1], 40)
        @Expect(tm.size, 3)
    }

    @TestCase
    func treeMapEmptyRemoveFirstLastNone(): Unit {
        let tm = TreeMap<Int64, Int64>()
        @Expect(tm.removeFirst().isNone(), true)
        @Expect(tm.removeLast().isNone(), true)
    }

    @TestCase
    func globalCollectArrayFromArrayList(): Unit {
        let src = ArrayList<Int64>()
        for (i in 0..5) { src.add(i) }
        let arr = collectArray<Int64>(src)
        @Expect(arr.size, 5)
        @Expect(arr[0], 0)
        @Expect(arr[4], 4)
    }

    @TestCase
    func globalContainsFunction(): Unit {
        let src = ArrayList<Int64>()
        for (i in 0..5) { src.add(i) }
        let containsFn = contains<Int64>(3)
        @Expect(containsFn(src), true)
        let absent = ArrayList<Int64>()
        for (i in 0..3) { absent.add(i) }
        @Expect(containsFn(absent), false)
    }

    @TestCase
    func globalCountAndIsEmpty(): Unit {
        let src = ArrayList<Int64>()
        for (i in 0..5) { src.add(i) }
        let empty = ArrayList<Int64>()
        @Expect(count<Int64>(src), 5)
        @Expect(count<Int64>(empty), 0)
        @Expect(isEmpty<Int64>(empty), true)
        @Expect(isEmpty<Int64>(src), false)
    }

    @TestCase
    func globalNoneFunction(): Unit {
        let src = ArrayList<Int64>()
        for (i in 0..5) { src.add(i) }
        @Expect(none<Int64>({ x => x > 100 })(src), true)
        @Expect(none<Int64>({ x => x >= 4 })(src), false)
    }

    @TestCase
    func globalMapMatchesMemberMap(): Unit {
        let src = ArrayList<Int64>()
        for (i in 0..5) { src.add(i) }
        let globalMapped = collectArrayList<Int64>(map<Int64, Int64>({ x => x * 2 })(src))
        let memberMapped = src.map({ x => x * 2 })
        @Expect(globalMapped, memberMapped)
    }
}
