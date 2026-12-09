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

func alSubscriptWrite99(a: ArrayList<Int64>): Unit {
    a[0] = 99
}

func alIntersperseDiscard(a: ArrayList<Int64>): Unit {
    let _ = a.intersperse(99)
}

func mkPairs22(): ArrayList<(Int64, Int64)> {
    let pairs = ArrayList<(Int64, Int64)>()
    pairs.add((21, 21))
    pairs.add((22, 22))
    return pairs
}

func mkPairs21(): ArrayList<(Int64, Int64)> {
    let pairs = ArrayList<(Int64, Int64)>()
    pairs.add((21, 21))
    return pairs
}

@Test
class TestCmePolicyMatrix {
    func alThrewCme(op: (ArrayList<Int64>) -> Unit): Bool {
        let al = ArrayList<Int64>()
        for (i in 0..8) { al.add(i) }
        let it = al.iterator()
        let _ = it.next()
        op(al)
        var threw = false
        try {
            let _ = it.next()
        } catch (e: ConcurrentModificationException) {
            threw = true
        }
        return threw
    }

    func llThrewCme(op: (LinkedList<Int64>) -> Unit): Bool {
        let ll = LinkedList<Int64>()
        for (i in 0..8) { ll.addLast(i) }
        let it = ll.iterator()
        let _ = it.next()
        op(ll)
        var threw = false
        try {
            let _ = it.next()
        } catch (e: ConcurrentModificationException) {
            threw = true
        }
        return threw
    }

    func hmThrewCme(op: (HashMap<Int64, Int64>) -> Unit): Bool {
        let m = HashMap<Int64, Int64>()
        for (i in 0..8) { m.add(i, i * 10) }
        let it = m.iterator()
        let _ = it.next()
        op(m)
        var threw = false
        try {
            let _ = it.next()
        } catch (e: ConcurrentModificationException) {
            threw = true
        }
        return threw
    }

    func hsThrewCme(op: (HashSet<Int64>) -> Unit): Bool {
        let s = HashSet<Int64>()
        for (i in 0..8) { s.add(i) }
        let it = s.iterator()
        let _ = it.next()
        op(s)
        var threw = false
        try {
            let _ = it.next()
        } catch (e: ConcurrentModificationException) {
            threw = true
        }
        return threw
    }

    func tmThrewCme(op: (TreeMap<Int64, Int64>) -> Unit): Bool {
        let m = TreeMap<Int64, Int64>()
        for (i in 0..8) { m.add(i, i * 10) }
        let it = m.iterator()
        let _ = it.next()
        op(m)
        var threw = false
        try {
            let _ = it.next()
        } catch (e: ConcurrentModificationException) {
            threw = true
        }
        return threw
    }

    func tsThrewCme(op: (TreeSet<Int64>) -> Unit): Bool {
        let s = TreeSet<Int64>()
        for (i in 0..8) { s.add(i) }
        let it = s.iterator()
        let _ = it.next()
        op(s)
        var threw = false
        try {
            let _ = it.next()
        } catch (e: ConcurrentModificationException) {
            threw = true
        }
        return threw
    }

    @TestCase
    func arrayListCmePolicyCells(): Unit {
        @Assert(alThrewCme({ a => a.add(99) }))
        @Assert(alThrewCme({ a => a.remove(at: 0) }))
        @Assert(alThrewCme({ a => a.clear() }))
        @Assert(!alThrewCme(alSubscriptWrite99))
        @Assert(alThrewCme({ a => a.sort() }))
        @Assert(alThrewCme({ a => a.sortDescending() }))
        @Assert(!alThrewCme(alIntersperseDiscard))
        @Assert(alThrewCme({ a => a.removeIf({ x => true }) }))
        @Assert(alThrewCme({ a => a.add(all: ArrayList<Int64>([21, 22])) }))
        @Assert(alThrewCme({ a => a.remove(2..4) }))
    }

    @TestCase
    func arrayListRemoveIfZeroRemovalsNoCme(): Unit {
        @Assert(!alThrewCme({ a => a.removeIf({ x => false }) }))
    }

    @TestCase
    func linkedListCmePolicyCells(): Unit {
        @Assert(llThrewCme({ l => l.addLast(99) }))
        @Assert(llThrewCme({ l => l.removeLast() }))
        @Assert(llThrewCme({ l => l.removeFirst() }))
        @Assert(llThrewCme({ l => l.clear() }))
        @Assert(!llThrewCme({ l => l.removeIf({ x => false }) }))
        @Assert(llThrewCme({ l => l.removeIf({ x => true }) }))
    }

    @TestCase
    func hashMapCmePolicyCells(): Unit {
        @Assert(!hmThrewCme({ m => m.add(3, 999) }))
        @Assert(hmThrewCme({ m => m.add(99, 99) }))
        @Assert(hmThrewCme({ m => m.remove(3) }))
        @Assert(!hmThrewCme({ m => m.remove(999) }))
        @Assert(hmThrewCme({ m => m.clear() }))
        @Assert(hmThrewCme({ m => m.add(all: mkPairs22()) }))
        @Assert(hmThrewCme({ m => m.remove(all: ArrayList<Int64>([0, 1])) }))
    }

    @TestCase
    func hashSetCmePolicyCells(): Unit {
        @Assert(!hsThrewCme({ s => s.add(3) }))
        @Assert(hsThrewCme({ s => s.add(99) }))
        @Assert(hsThrewCme({ s => s.remove(3) }))
        @Assert(!hsThrewCme({ s => s.remove(999) }))
        @Assert(hsThrewCme({ s => s.clear() }))
        @Assert(hsThrewCme({ s => s.add(all: ArrayList<Int64>([21, 22])) }))
        @Assert(hsThrewCme({ s => s.remove(all: ArrayList<Int64>([0, 1])) }))
    }

    @TestCase
    func treeMapCmePolicyCells(): Unit {
        @Assert(!tmThrewCme({ m => m.add(3, 999) }))
        @Assert(tmThrewCme({ m => m.add(99, 99) }))
        @Assert(tmThrewCme({ m => m.remove(3) }))
        @Assert(tmThrewCme({ m => m.removeFirst() }))
        @Assert(tmThrewCme({ m => m.clear() }))
        @Assert(tmThrewCme({ m => m.add(all: mkPairs21()) }))
    }

    @TestCase
    func treeSetCmePolicyCells(): Unit {
        @Assert(!tsThrewCme({ s => s.add(3) }))
        @Assert(tsThrewCme({ s => s.add(99) }))
        @Assert(tsThrewCme({ s => s.remove(3) }))
        @Assert(tsThrewCme({ s => s.removeFirst() }))
        @Assert(tsThrewCme({ s => s.clear() }))
        @Assert(tsThrewCme({ s => s.add(all: ArrayList<Int64>([21])) }))
    }
}
