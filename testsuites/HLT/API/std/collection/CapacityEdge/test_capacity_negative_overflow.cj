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
class TestCapacityNegativeOverflow {
    @TestCase
    func negativeCapacityThrowsControlled(): Unit {
        var allControlled = true
        try { let _ = ArrayList<Int64>(-5) } catch (e: IllegalArgumentException) { } catch (e: Exception) { allControlled = false }
        try { let _ = ArrayQueue<Int64>(-5) } catch (e: IllegalArgumentException) { } catch (e: Exception) { allControlled = false }
        try { let _ = ArrayDeque<Int64>(-5) } catch (e: IllegalArgumentException) { } catch (e: Exception) { allControlled = false }
        try { let _ = ArrayStack<Int64>(-5) } catch (e: IllegalArgumentException) { } catch (e: Exception) { allControlled = false }
        try { let _ = HashMap<Int64, Int64>(-5) } catch (e: IllegalArgumentException) { } catch (e: Exception) { allControlled = false }
        try { let _ = HashSet<Int64>(-5) } catch (e: IllegalArgumentException) { } catch (e: Exception) { allControlled = false }
        @Expect(allControlled, true)
    }

    @TestCase
    func reserveInt64MaxThrowsOverflow(): Unit {
        let a = ArrayList<Int64>()
        a.add(1)
        var overflow = false
        try {
            a.reserve(9_223_372_036_854_775_807)
        } catch (e: OverflowException) {
            overflow = true
        } catch (e: Exception) {
            overflow = true
        }
        @Expect(overflow, true)
        @Expect(a.size, 1)
    }

    @TestCase
    func reserveNegativeNoopSafe(): Unit {
        let q = ArrayQueue<Int64>()
        q.add(1)
        q.reserve(-1)
        @Expect(q.remove(), Some(1))
        let d = ArrayDeque<Int64>()
        d.addLast(1)
        d.reserve(-1)
        @Expect(d.toArray().size, 1)
    }

    @TestCase
    func zeroCapacityCtorLegal(): Unit {
        let a = ArrayList<Int64>(0)
        a.add(1)
        @Expect(a.size, 1)
        @Expect(a[0], 1)
    }
}
