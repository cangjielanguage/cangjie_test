/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// EXEC: %compiler %cmp_opt -o %n.%suffix %f --test
// EXEC: %run %run_opt %n.%suffix %run_args

import std.collection.*

// Regression for issue #1512 (AUDIT-534) in the non-ohos ArrayList HOFs:
// flatMap/forEach/map/all/any/none/filter/filterMap/fold/reduce read slots
// from a frozen range without any modification guard: a callback that
// called clear() zeroed the buffer and the next iteration dereferenced the
// zeroed slot, crashing with SIGSEGV. The iterator and removeIf already
// implement the fail-fast contract (ConcurrentModificationException via
// myVersion); the HOFs now do the same, checked right after each callback
// returns (so a modification in the last callback is also detected), and
// before any further slot access.
//
// Note: the transform execution order of map is NOT guaranteed by the API
// contract (decided at review: no order promise, use forEach when a
// deterministic order is needed), so no test asserts a specific order here.

@Test
class ArrayListHofCmeTest {
    // The original SIGSEGV PoC: clear() inside the callback must now throw CME
    // instead of dereferencing zeroed slots
    @TestCase
    func forEachClearThrows(): Unit {
        let al = ArrayList<Int64>([1, 2, 3])
        let visits = ArrayList<Int64>()
        try {
            al.forEach { it =>
                visits.add(1)
                al.clear()
            }
            @Assert(false)
        } catch (e: ConcurrentModificationException) {
            @Expect(e.message, "The action cannot contain a modify operation.")
        }
        @Expect(visits.size, 1)
    }

    // Every safe HOF must detect structural modification inside its callback
    @TestCase
    func allHofsDetectModification(): Unit {
        // predicate-taking HOFs: clear() inside the callback
        let a = ArrayList<Int64>([1, 2, 3])
        try {
            a.filter { _ => a.clear(); true }
            @Assert(false)
        } catch (e: ConcurrentModificationException) {
            @Expect(e.message, "The predicate cannot contain a modify operation.")
        }
        let b = ArrayList<Int64>([1, 2, 3])
        try {
            b.all { _ => b.clear(); true }
            @Assert(false)
        } catch (e: ConcurrentModificationException) {
            @Expect(e.message, "The predicate cannot contain a modify operation.")
        }
        let c = ArrayList<Int64>([1, 2, 3])
        try {
            c.any { _ => c.clear(); false }
            @Assert(false)
        } catch (e: ConcurrentModificationException) {
            @Expect(e.message, "The predicate cannot contain a modify operation.")
        }
        let d = ArrayList<Int64>([1, 2, 3])
        try {
            d.none { _ => d.clear(); false }
            @Assert(false)
        } catch (e: ConcurrentModificationException) {
            @Expect(e.message, "The predicate cannot contain a modify operation.")
        }

        // transform-taking HOFs: clear() inside the callback
        let e = ArrayList<Int64>([1, 2, 3])
        try {
            e.map<Int64> { _ => e.clear(); 1 }
            @Assert(false)
        } catch (e2: ConcurrentModificationException) {
            @Expect(e2.message, "The transform cannot contain a modify operation.")
        }
        let f = ArrayList<Int64>([1, 2, 3])
        try {
            f.filterMap<Int64> { _ => f.clear(); Some(1) }
            @Assert(false)
        } catch (e2: ConcurrentModificationException) {
            @Expect(e2.message, "The transform cannot contain a modify operation.")
        }
        let fm = ArrayList<Int64>([1, 2, 3])
        try {
            fm.flatMap<Int64> { _ => fm.clear(); ArrayList<Int64>([1]) }
            @Assert(false)
        } catch (e2: ConcurrentModificationException) {
            @Expect(e2.message, "The transform cannot contain a modify operation.")
        }

        // operation-taking HOFs: clear() inside the callback
        let g = ArrayList<Int64>([1, 2, 3])
        try {
            g.fold(0) { _, _ => g.clear(); 1 }
            @Assert(false)
        } catch (e2: ConcurrentModificationException) {
            @Expect(e2.message, "The operation cannot contain a modify operation.")
        }
        let h = ArrayList<Int64>([1, 2, 3])
        try {
            h.reduce { _, _ => h.clear(); 1 }
            @Assert(false)
        } catch (e2: ConcurrentModificationException) {
            @Expect(e2.message, "The operation cannot contain a modify operation.")
        }

        // add() inside a callback is a structural modification too
        let i = ArrayList<Int64>([1, 2, 3])
        try {
            i.forEach { _ => i.add(9) }
            @Assert(false)
        } catch (e2: ConcurrentModificationException) {
            @Expect(e2.message, "The action cannot contain a modify operation.")
        }
    }

    // Callbacks that do not modify the list must behave exactly as before
    @TestCase
    func noModifyRegression(): Unit {
        let al = ArrayList<Int64>([1, 2, 3, 4, 5])
        @Expect(al.map<Int64> { x => x * 2 }.toString(), "[2, 4, 6, 8, 10]")
        @Expect(al.filter { x => x % 2 == 0 }.toString(), "[2, 4]")
        @Expect(al.filterMap<Int64> { x => if (x > 2) { Some(x) } else { None<Int64> } }.toString(), "[3, 4, 5]")
        @Expect(al.flatMap<Int64> { x => ArrayList<Int64>([x, x * 10]) }.toString(), "[1, 10, 2, 20, 3, 30, 4, 40, 5, 50]")
        var sum = 0
        let collected = ArrayList<Int64>()
        al.forEach { x => collected.add(x) }
        sum = collected.fold(0) { acc, x => acc + x }
        @Expect(sum, 15)
        @Expect(al.all { x => x > 0 }, true)
        @Expect(al.any { x => x > 4 }, true)
        @Expect(al.none { x => x > 5 }, true)
        @Expect(al.fold(0) { acc, x => acc + x }, 15)
        @Expect(al.reduce { acc, x => acc + x }.getOrThrow(), 15)
    }
}

