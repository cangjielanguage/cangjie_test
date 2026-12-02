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

func noopKV(k: Int64, v: Int64): Unit {
    let _ = k
    let _ = v
}

func cmeOnNext(body: () -> Unit): Bool {
    var threw = false
    try {
        body()
    } catch (e: ConcurrentModificationException) {
        threw = true
    }
    return threw
}

@Test
class TestTreeIterModification {
    @TestCase
    func treeMapIteratorCmeAfterAdd(): Unit {
        let tm = TreeMap<Int64, Int64>()
        for (i in 0..10) {
            tm.add(i, i)
        }
        let it = tm.iterator()
        let _ = it.next()
        let _ = it.next()
        tm.add(100, 100)
        @Assert(cmeOnNext {
            let _ = it.next()
        })
    }

    @TestCase
    func treeMapIteratorCmeAfterRemove(): Unit {
        let tm = TreeMap<Int64, Int64>()
        for (i in 0..10) {
            tm.add(i, i)
        }
        let it2 = tm.iterator()
        let _ = it2.next()
        let _ = tm.remove(0)
        @Assert(cmeOnNext {
            let _ = it2.next()
        })
    }

    @TestCase
    func treeMapForwardCmeAfterAdd(): Unit {
        let tm = TreeMap<Int64, Int64>()
        for (i in 0..10) {
            tm.add(i, i)
        }
        let f = tm.forward(5, inclusive: true)
        let _ = f.next()
        tm.add(101, 101)
        @Assert(cmeOnNext {
            let _ = f.next()
        })
    }

    @TestCase
    func treeMapForwardCmeAfterRemove(): Unit {
        let tm = TreeMap<Int64, Int64>()
        for (i in 0..10) {
            tm.add(i, i)
        }
        let f2 = tm.forward(3, inclusive: true)
        let _ = f2.next()
        let _ = tm.remove(3)
        @Assert(cmeOnNext {
            let _ = f2.next()
        })
    }

    @TestCase
    func treeMapBackwardCmeAfterRemove(): Unit {
        let tm = TreeMap<Int64, Int64>()
        for (i in 0..10) {
            tm.add(i, i)
        }
        let b = tm.backward(8, inclusive: true)
        let _ = b.next()
        let _ = tm.remove(8)
        @Assert(cmeOnNext {
            let _ = b.next()
        })
    }

    @TestCase
    func treeMapForEachAfterModificationNoThrow(): Unit {
        let tm = TreeMap<Int64, Int64>()
        for (i in 0..10) {
            tm.add(i, i)
        }
        tm.add(100, 100)
        var ok = true
        try {
            tm.forEach(noopKV)
        } catch (e: Exception) {
            ok = false
        }
        @Expect(ok, true)
    }

    @TestCase
    func treeMapIteratorCmeAfterClear(): Unit {
        let tm2 = TreeMap<Int64, Int64>()
        for (i in 0..5) {
            tm2.add(i, i)
        }
        let it3 = tm2.iterator()
        let _ = it3.next()
        tm2.clear()
        @Assert(cmeOnNext {
            let _ = it3.next()
        })
    }

    @TestCase
    func treeMapFreshIteratorAfterCleanEmpty(): Unit {
        let tm2 = TreeMap<Int64, Int64>()
        for (i in 0..5) {
            tm2.add(i, i)
        }
        tm2.clear()
        let it4 = tm2.iterator()
        @Expect(it4.next().isNone(), true)
        let f = tm2.forward(1, inclusive: true)
        @Expect(f.next().isNone(), true)
    }

    @TestCase
    func treeSetIteratorCmeAfterAdd(): Unit {
        let ts = TreeSet<Int64>()
        for (i in 0..10) {
            ts.add(i)
        }
        let tsit = ts.iterator()
        let _ = tsit.next()
        ts.add(100)
        var threw = false
        try {
            let _ = tsit.next()
        } catch (e: ConcurrentModificationException) {
            threw = true
        }
        @Assert(threw)
    }

    @TestCase
    func treeSetIteratorCmeAfterRemove(): Unit {
        let ts = TreeSet<Int64>()
        for (i in 0..10) {
            ts.add(i)
        }
        let tsit2 = ts.iterator()
        let _ = tsit2.next()
        let _ = ts.remove(0)
        var threw = false
        try {
            let _ = tsit2.next()
        } catch (e: ConcurrentModificationException) {
            threw = true
        }
        @Assert(threw)
    }
}
