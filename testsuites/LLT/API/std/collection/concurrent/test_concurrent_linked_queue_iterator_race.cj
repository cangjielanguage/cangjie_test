/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// AUDIT-203 / issue 1515 residue: ConcurrentLinkedQueueIterator.next() must not
// read a view slot that a concurrent remove() has already cleared (zeroValue
// dereference SIGSEGV for structs with String fields). Fix hands the element
// out from getAllocated() instead of re-reading the view slot.
// EXEC: %compiler %cmp_opt -o %n.%suffix %f %cmp_utest_opt --test
// EXEC: %run %run_opt %n.%suffix %run_utest_opt %run_args

import std.collection.*
import std.collection.concurrent.*
import std.convert.*
import std.sync.*

struct Rec {
    let id: Int64
    let name: String
    init(id: Int64, name: String) {
        this.id = id
        this.name = name
    }
}

@Test
public class Test_concurrent_linked_queue_iterator_race {
    // 迭代与并发 remove() 交错的 stress：struct 含 String 字段（AUDIT-203 的
    // SIGSEGV 载体），多轮放大竞态窗口——全程不崩溃、遍历到的元素均为入队过的
    // 合法元素（无 zeroValue 幻影、无重复）。
    @TestCase
    func case_iterator_concurrent_remove_stress(): Unit {
        for (round in 0..50) {
            let q = ConcurrentLinkedQueue<Rec>()
            for (i in 0..200) {
                q.enqueue(Rec(Int64(i), "name${i}"))
            }
            let consumer = spawn {
                for (_ in 0..100) {
                    let _ = q.remove()
                }
            }
            let visited = HashSet<Int64>()
            var count: Int64 = 0
            for (e in q) {
                visited.add(e.id)
                count++
            }
            consumer.get()
            @Assert(count, Int64(visited.size))
            for (id in visited) {
                @Assert(id >= 0 && id < 200)
            }
        }
    }

    // 无并发时的顺序语义：元素按入队顺序完整遍历。
    @TestCase
    func case_iterator_sequential_order(): Unit {
        let q = ConcurrentLinkedQueue<String>()
        for (i in 0..100) {
            q.enqueue("e${i}")
        }
        var count: Int64 = 0
        for (e in q) {
            @Assert(e, "e${count}")
            count++
        }
        @Assert(count, 100)
    }

    // 边界：空队列遍历零元素；全部消费后遍历零元素。
    @TestCase
    func case_iterator_empty_and_fully_consumed(): Unit {
        let q = ConcurrentLinkedQueue<String>()
        var seen1: Int64 = 0
        for (e in q) {
            seen1++
        }
        @Assert(seen1, 0)
        for (i in 0..10) {
            q.enqueue("x${i}")
        }
        for (_ in 0..10) {
            let _ = q.remove()
        }
        var seen2: Int64 = 0
        for (e in q) {
            seen2++
        }
        @Assert(seen2, 0)
    }
}
