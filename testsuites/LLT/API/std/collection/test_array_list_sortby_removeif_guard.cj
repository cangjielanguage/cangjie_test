/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// AUDIT-534 / issue 1512 residue: std.sort.sort(ArrayList) (all 4 non-deprecated
// overloads) and ArrayList.sortBy passed the backing array view directly to the
// sort kernels with no version check - a comparator/key callback calling clear()
// zeroed the slots and the next comparison dereferenced zeroed elements
// (SIGSEGV). Fix: sort a snapshot (toArray) copy and write it back only when the
// version is unchanged, throwing ConcurrentModificationException otherwise;
// removeIf's lockVersion snapshot moved above the loop for consistency with the
// other HOFs.
// EXEC: %compiler %cmp_opt -o %n.%suffix %f %cmp_utest_opt --test
// EXEC: %run %run_opt %n.%suffix %run_utest_opt %run_args

package std.collection.fixtest

import std.collection.*
import std.sort.*
import std.unittest.*
import std.core.*
import std.unittest.testmacro.*

// Comparable 重入探针：compare 在排序中被调用时清空外部列表。
// 快照方案下排序在副本上进行、元素引用由快照持有，排序完成后版本校验抛 CME。
class ReentrantElem <: Comparable<ReentrantElem> {
    let v: Int64
    let hook: ArrayList<ReentrantElem>
    init(v: Int64, hook: ArrayList<ReentrantElem>) {
        this.v = v
        this.hook = hook
    }
    public func compare(other: ReentrantElem): Ordering {
        if (v == 7) {
            hook.clear()
        }
        if (v < other.v) {
            Ordering.LT
        } else if (v > other.v) {
            Ordering.GT
        } else {
            Ordering.EQ
        }
    }
}

@Test
public class Test_array_list_sortby_removeif_guard {
    // sortBy 守卫：回调中 clear() 清零槽位后，修复前下一次比较直接解引用
    // 已清零元素（SIGSEGV）；修复后排序在快照上完成，版本校验抛
    // ConcurrentModificationException。
    @TestCase
    func case_sortby_comparator_clear_cme(): Unit {
        let q = ArrayList<String>()
        for (i in 0..1000) {
            q.add("item${i}")
        }
        let cmp: (String, String) -> Ordering = { a: String, b: String =>
            if (a == "item100") {
                q.clear()
            }
            if (a <= b) {
                Ordering.LT
            } else {
                Ordering.GT
            }
        }
        try {
            q.sortBy(comparator: cmp)
        } catch (e: ConcurrentModificationException) {
            return
        }
        // 修复未生效时：无异常（排序在已清零槽位上继续）或 SIGSEGV
        @Assert(false)
    }

    // removeIf 守卫回归：回调中 clear() 必须抛 ConcurrentModificationException。
    @TestCase
    func case_removeif_callback_clear_cme(): Unit {
        let q = ArrayList<String>()
        for (i in 0..100) {
            q.add("e${i}")
        }
        try {
            q.removeIf({ e: String =>
                if (e == "e50") {
                    q.clear()
                }
                false
            })
        } catch (e: ConcurrentModificationException) {
            return
        }
        @Assert(false)
    }

    // size=2 边界：排序只有一轮比较，回调在最后一轮比较内 clear 也必被检出
    // （快照方案在排序完成后无条件校验版本，不依赖比较次数）。
    @TestCase
    func case_sortby_size2_last_compare_clear_cme(): Unit {
        let q = ArrayList<String>(["b", "a"])
        let cmp: (String, String) -> Ordering = { a: String, b: String =>
            if (a == "b") {
                q.clear()
            }
            if (a <= b) {
                Ordering.LT
            } else {
                Ordering.GT
            }
        }
        try {
            q.sortBy(comparator: cmp)
        } catch (e: ConcurrentModificationException) {
            return
        }
        @Assert(false)
    }

    // std.sort.sort(ArrayList, by!)：比较器重入 clear，版本校验抛 CME。
    @TestCase
    func case_sort_by_callback_clear_cme(): Unit {
        let q = ArrayList<String>()
        for (i in 0..1000) {
            q.add("item${i}")
        }
        let cmp: (String, String) -> Ordering = { a: String, b: String =>
            if (a == "item100") {
                q.clear()
            }
            if (a <= b) {
                Ordering.LT
            } else {
                Ordering.GT
            }
        }
        try {
            sort(q, by: cmp)
        } catch (e: ConcurrentModificationException) {
            return
        }
        @Assert(false)
    }

    // std.sort.sort(ArrayList, lessThan!)：比较器重入 clear，版本校验抛 CME。
    @TestCase
    func case_sort_lessthan_callback_clear_cme(): Unit {
        let q = ArrayList<String>()
        for (i in 0..1000) {
            q.add("item${i}")
        }
        let less: (String, String) -> Bool = { a: String, b: String =>
            if (a == "item100") {
                q.clear()
            }
            a <= b
        }
        try {
            sort(q, lessThan: less)
        } catch (e: ConcurrentModificationException) {
            return
        }
        @Assert(false)
    }

    // std.sort.sort(ArrayList, key!)：key 回调重入 clear，版本校验抛 CME。
    @TestCase
    func case_sort_key_callback_clear_cme(): Unit {
        let q = ArrayList<Int64>()
        for (i in 0..1000) {
            q.add(i)
        }
        let key: (Int64) -> Int64 = { x: Int64 =>
            if (x == 100) {
                q.clear()
            }
            -x
        }
        try {
            sort(q, key: key)
        } catch (e: ConcurrentModificationException) {
            return
        }
        @Assert(false)
    }

    // std.sort.sort(ArrayList, stable!, descending!)：无显式比较器，重入点是
    // T.compare；快照方案下 T.compare 重入 clear 同样被版本校验捕获。
    @TestCase
    func case_sort_comparable_reentrant_clear_cme(): Unit {
        let q = ArrayList<ReentrantElem>()
        for (i in 0..100) {
            q.add(ReentrantElem(i, q))
        }
        try {
            sort(q, stable: false, descending: false)
        } catch (e: ConcurrentModificationException) {
            return
        }
        @Assert(false)
    }

    // 正常路径回归：无回调修改时不误伤——4 个重载排序结果正确。
    @TestCase
    func case_sort_normal_semantics(): Unit {
        let a = ArrayList<Int64>()
        for (i in 0..50) {
            a.add((i * 37) % 50)
        }
        sort(a, stable: true, descending: false)
        for (i in 1..a.size) {
            @Assert(a[i - 1] <= a[i])
        }

        let b = ArrayList<Int64>()
        for (i in 0..50) {
            b.add((i * 37) % 50)
        }
        sort(b, by: { x: Int64, y: Int64 =>
            if (x < y) {
                Ordering.LT
            } else if (x > y) {
                Ordering.GT
            } else {
                Ordering.EQ
            }
        }, stable: false, descending: true)
        for (i in 1..b.size) {
            @Assert(b[i - 1] >= b[i])
        }

        let c = ArrayList<Int64>()
        for (i in 0..50) {
            c.add((i * 37) % 50)
        }
        sort(c, lessThan: { x: Int64, y: Int64 => x < y }, stable: true)
        for (i in 1..c.size) {
            @Assert(c[i - 1] <= c[i])
        }

        let d = ArrayList<Int64>()
        for (i in 0..50) {
            d.add((i * 37) % 50)
        }
        sort(d, key: { x: Int64 => -x }, stable: false)
        for (i in 1..d.size) {
            @Assert(d[i - 1] >= d[i])
        }
    }

    // sortBy/removeIf 正常路径回归：排序与过滤结果正确。
    @TestCase
    func case_sortby_removeif_normal_semantics(): Unit {
        let q = ArrayList<Int64>()
        for (i in 0..100) {
            q.add(100 - i)   // 逆序 100..1
        }
        let cmp: (Int64, Int64) -> Ordering = { a: Int64, b: Int64 =>
            if (a < b) {
                Ordering.LT
            } else {
                Ordering.GT
            }
        }
        q.sortBy(comparator: cmp)
        @Assert(q.size, 100)
        for (i in 0..100) {
            @Assert(q.get(i), i + 1)
        }
        q.removeIf({ e: Int64 => e % 2 == 0 })
        @Assert(q.size, 50)
        for (e in q) {
            @Assert(e % 2, 1)
        }
    }
}
