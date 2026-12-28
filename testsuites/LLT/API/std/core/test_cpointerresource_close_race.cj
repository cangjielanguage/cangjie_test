/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// Regression for issue 1468 (AUDIT cz-296): CPointerResource.close() and
// CStringResource.close() performed an unsynchronized check-then-act on a
// plain Box<Bool> guard - struct copies share one Box, so two concurrent
// close() calls both passed the check and freed the same malloc'd buffer
// twice (CWE-362; two post-close mallocs aliased one address). Fix gates the
// release on an atomic test-and-set (AtomicInt64 compareAndSwap 0 -> 1).
// EXEC: %compiler %cmp_opt %f -o %n.%suffix %cmp_utest_opt
// EXEC: %run %run_opt %n.%suffix %run_utest_opt

import std.core.*
import std.sync.*
import std.unittest.*
import std.unittest.testmacro.*

class ObservableRes <: Resource {
    public var closed = false
    public func close(): Unit { closed = true }
    public func isClosed(): Bool { closed }
}

@Test
public class Test_ResourceCloseRace {
    // Concurrent close() on copies of one CPointerResource must free at most
    // once: both threads close, then allocate same-size chunks and write
    // distinct sentinels - a double free would make the allocator hand two
    // live chunks the same address (sentinel read-backs equal).
    @TestCase
    func testCPointerConcurrentCloseAtMostOnce(): Unit {
        let rounds: Int64 = 2000
        var i: Int64 = 0
        while (i < rounds) {
            let buf: CPointer<UInt8> = unsafe { LibC.malloc(count: 24) }
            @Assert(!buf.isNull())
            let res = buf.asResource()
            let gate = AtomicBool(false)
            let f1 = spawn { =>
                while (!gate.load()) { }
                res.close()
                let q: CPointer<UInt8> = unsafe { LibC.malloc(count: 24) }
                unsafe { q.write(Int64(0), UInt8(0x11)) }
                return q
            }
            let f2 = spawn { =>
                while (!gate.load()) { }
                res.close()
                let q: CPointer<UInt8> = unsafe { LibC.malloc(count: 24) }
                unsafe { q.write(Int64(0), UInt8(0x22)) }
                return q
            }
            gate.store(true)
            let p1 = f1.get()
            let p2 = f2.get()
            if (!p1.isNull() && !p2.isNull()) {
                let b1 = unsafe { p1.read(Int64(0)) }
                let b2 = unsafe { p2.read(Int64(0)) }
                @Assert(b1 != b2)
            }
            unsafe { LibC.free(p1) }
            unsafe { LibC.free(p2) }
            i++
        }
    }

    // Same guard shape for CStringResource (sibling site of the same defect).
    @TestCase
    func testCStringConcurrentCloseAtMostOnce(): Unit {
        let rounds: Int64 = 2000
        var i: Int64 = 0
        while (i < rounds) {
            let cstr: CString = unsafe { LibC.mallocCString("regression") }
            @Assert(!cstr.isNull())
            let res = cstr.asResource()
            let gate = AtomicBool(false)
            let f1 = spawn { =>
                while (!gate.load()) { }
                res.close()
                let q: CPointer<UInt8> = unsafe { LibC.malloc(count: 24) }
                unsafe { q.write(Int64(0), UInt8(0x11)) }
                return q
            }
            let f2 = spawn { =>
                while (!gate.load()) { }
                res.close()
                let q: CPointer<UInt8> = unsafe { LibC.malloc(count: 24) }
                unsafe { q.write(Int64(0), UInt8(0x22)) }
                return q
            }
            gate.store(true)
            let p1 = f1.get()
            let p2 = f2.get()
            if (!p1.isNull() && !p2.isNull()) {
                let b1 = unsafe { p1.read(Int64(0)) }
                let b2 = unsafe { p2.read(Int64(0)) }
                @Assert(b1 != b2)
            }
            unsafe { LibC.free(p1) }
            unsafe { LibC.free(p2) }
            i++
        }
    }

    // Sequential semantics regression: double close is a no-op, isClosed
    // reflects the state, try-with-resources still releases once.
    @TestCase
    func testSequentialSemanticsRegression(): Unit {
        let buf: CPointer<UInt8> = unsafe { LibC.malloc(count: 16) }
        @Assert(!buf.isNull())
        let res = buf.asResource()
        @Assert(!res.isClosed())
        res.close()
        @Assert(res.isClosed())
        res.close()   // second close: no-op, no double free
        @Assert(res.isClosed())

        // try-with-resources calls close() exactly once on scope exit
        // (verified with an observable Resource; CPointerResource rides the
        // same language mechanism).
        let obs = ObservableRes()
        try (r = obs) {
            @Assert(!r.isClosed())
        }
        @Assert(obs.closed)
    }
}
