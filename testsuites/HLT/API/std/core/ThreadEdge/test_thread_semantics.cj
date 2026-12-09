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

import std.sync.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
class TestThreadSemantics {
    @TestCase
    func futureGetResult(): Unit {
        let f = spawn { 42 }
        @Expect(f.get(), 42)
        @Expect(f.get(), 42)
    }

    @TestCase
    func futureCompute(): Unit {
        let f = spawn {
            var s = 0
            for (i in 1..1000) { s += i }
            s
        }
        @Expect(f.get(), 499500)
    }

    @TestCase
    func threadIdsDiffer(): Unit {
        let mainId = Thread.currentThread.id
        let f = spawn { Thread.currentThread.id }
        @Expect(f.get() != mainId, true)
    }

    @TestCase
    func cancelIsSignalOnly(): Unit {
        let f = spawn {
            sleep(2000 * Duration.millisecond)
            7
        }
        f.cancel()
        @Expect(f.get(), 7)
    }

    @TestCase
    func threadLocalInitiallyNone(): Unit {
        let tl = ThreadLocal<Int64>()
        @Expect(tl.get().isNone(), true)
    }

    @TestCase
    func threadLocalSetGet(): Unit {
        let tl = ThreadLocal<Int64>()
        tl.set(Some(100))
        @Expect(tl.get().getOrThrow(), 100)
        tl.set(None)
        @Expect(tl.get().isNone(), true)
    }

    @TestCase
    func threadLocalIsolation(): Unit {
        let tl = ThreadLocal<Int64>()
        tl.set(Some(100))
        let child = spawn { tl.set(Some(300)); tl.get() }
        @Expect(child.get().getOrThrow(), 300)
        @Expect(tl.get().getOrThrow(), 100)
        let child2 = spawn { tl.get() }
        @Expect(child2.get().isNone(), true)
    }

    @TestCase
    func atomicCountingExact(): Unit {
        let counter = AtomicInt64(0)
        let fs = Array<Future<Unit>>(8, { i => spawn {
            for (i in 0..10000) { counter.fetchAdd(1) }
        } })
        for (f in fs) { f.get() }
        @Expect(counter.load(), 80000)
    }
}
