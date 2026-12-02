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

class LyingColl <: Collection<Int64> {
    let items: ArrayList<Int64>
    let declaredSize: Int64
    init(items: ArrayList<Int64>, declaredSize: Int64) {
        this.items = items
        this.declaredSize = declaredSize
    }
    public prop size: Int64 {
        get() { declaredSize }
    }
    public func isEmpty(): Bool {
        declaredSize == 0
    }
    public func toArray(): Array<Int64> {
        items.toArray()
    }
    public func iterator(): Iterator<Int64> {
        LyingIter(items.toArray())
    }
}

class LyingIter <: Iterator<Int64> {
    let arr: Array<Int64>
    var pos: Int64 = 0
    init(arr: Array<Int64>) {
        this.arr = arr
    }
    public func next(): Option<Int64> {
        if (pos >= arr.size) {
            return None
        }
        let v = arr[pos]
        pos += 1
        return Some(v)
    }
}

func mkLying(n: Int64, declared: Int64): LyingColl {
    let items = ArrayList<Int64>()
    for (i in 0..n) {
        items.add(i)
    }
    return LyingColl(items, declared)
}

@Test
class TestDequeFamily {
    @TestCase
    func linkedListCtorUnderDeclaredRobust(): Unit {
        let ll = LinkedList<Int64>(mkLying(10, 3))
        var cnt = 0
        for (_x in ll) {
            cnt += 1
        }
        @Expect(ll.size, 10)
        @Expect(cnt, 10)
    }

    @TestCase
    func linkedListCtorOverDeclaredNoGhosts(): Unit {
        let ll = LinkedList<Int64>(mkLying(3, 10))
        var cnt = 0
        for (_x in ll) {
            cnt += 1
        }
        @Expect(ll.size, 3)
        @Expect(cnt, 3)
    }

    @TestCase
    func linkedListCtorExactBaseline(): Unit {
        let ll = LinkedList<Int64>(mkLying(10, 10))
        @Expect(ll.size, 10)
    }

    @TestCase
    func arrayQueueReserveNegativeNoopFifo(): Unit {
        let aq = ArrayQueue<Int64>()
        aq.reserve(0)
        aq.reserve(-5)
        for (i in 0..100) {
            aq.add(i)
        }
        for (i in 0..100) {
            @Expect(aq.remove().getOrThrow(), i)
        }
        @Expect(aq.size, 0)
    }

    @TestCase
    func arrayQueueReserve1000Fifo(): Unit {
        let aq = ArrayQueue<Int64>()
        aq.reserve(1000)
        for (i in 0..1000) {
            aq.add(i)
        }
        for (i in 0..1000) {
            @Expect(aq.remove().getOrThrow(), i)
        }
    }

    @TestCase
    func arrayStackReserveNegativeNoopLifo(): Unit {
        let ast = ArrayStack<Int64>()
        ast.reserve(0)
        ast.reserve(-5)
        for (i in 0..100) {
            ast.add(i)
        }
        for (i in 1..101) {
            @Expect(ast.remove().getOrThrow(), 100 - i)
        }
        @Expect(ast.size, 0)
    }

    @TestCase
    func arrayQueueChurnAcrossGrowThresholds(): Unit {
        let aq = ArrayQueue<Int64>()
        for (round in 0..5) {
            let base = round * 1000
            for (i in 0..1000) {
                aq.add(base + i)
            }
            for (i in 0..1000) {
                @Expect(aq.remove().getOrThrow(), base + i)
            }
        }
        @Expect(aq.size, 0)
    }

    @TestCase
    func arrayStackDepth5000Lifo(): Unit {
        let ast = ArrayStack<Int64>()
        for (i in 0..5000) {
            ast.add(i)
        }
        for (i in 1..5001) {
            @Expect(ast.remove().getOrThrow(), 5000 - i)
        }
        @Expect(ast.size, 0)
    }

    @TestCase
    func arrayQueueIteratorFifoOrder(): Unit {
        let aq = ArrayQueue<Int64>()
        for (i in 0..10) {
            aq.add(i)
        }
        var j = 0
        for (x in aq) {
            @Expect(x, j)
            j += 1
        }
        @Expect(j, 10)
    }

    @TestCase
    func arrayStackIterableCount(): Unit {
        let ast = ArrayStack<Int64>()
        for (i in 0..10) {
            ast.add(i)
        }
        var j = 0
        for (_x in ast) {
            j += 1
        }
        @Expect(j, 10)
    }

    @TestCase
    func arrayDequeFifoReserveDataLoss(): Unit {
        let d = ArrayDeque<Int64>()
        for (i in 1..5) {
            d.addLast(i)
        }
        let _ = d.removeFirst()
        let _ = d.removeFirst()
        d.addLast(5)
        d.addLast(6)
        @Expect(d.toArray().toString(), "[3, 4, 5, 6]")
        d.reserve(50)
        @Expect(d.size, 4)
        @Expect(d.toArray().toString(), "[3, 4, 5, 6]")
        var bad = 0
        for (i in 0..d.size) {
            let v = d.removeFirst()
            if (v.getOrThrow() != 3 + i) {
                bad += 1
            }
        }
        @Expect(bad, 0)
        @Expect(d.size, 0)
    }
}
