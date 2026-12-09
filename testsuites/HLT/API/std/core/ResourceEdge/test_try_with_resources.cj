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

import std.unittest.*
import std.unittest.testmacro.*

class Recorder {
    var log: String = ""
    func mark(m: String): Unit {
        log = log + m
    }
}

class TrackedRes <: Resource {
    let name: String
    let rec: Recorder
    let throwOnClose: Bool
    var closed: Bool = false
    init(name: String, rec: Recorder, throwOnClose!: Bool = false) {
        this.name = name
        this.rec = rec
        this.throwOnClose = throwOnClose
    }
    public func isClosed(): Bool { return closed }
    public func close(): Unit {
        closed = true
        rec.mark("close:${name};")
        if (throwOnClose) {
            throw IllegalStateException("close-failed-${name}")
        }
    }
}

@Test
class TestTryWithResources {
    @TestCase
    func autoCloseOnNormalPath(): Unit {
        let rec = Recorder()
        var bodyOpen = true
        try (r = TrackedRes("A", rec)) {
            bodyOpen = !r.isClosed()
        }
        @Expect(bodyOpen, true)
        @Expect(rec.log, "close:A;")
    }

    @TestCase
    func closeRunsOnExceptionPath(): Unit {
        let rec = Recorder()
        var caught = false
        try {
            try (r = TrackedRes("B", rec)) {
                rec.mark("body;")
                throw IllegalArgumentException("boom-body")
            }
        } catch (e: IllegalArgumentException) {
            caught = true
        }
        @Expect(rec.log, "body;close:B;")
        @Expect(caught, true)
    }

    @TestCase
    func nestedCloseReverseOrder(): Unit {
        let rec = Recorder()
        try (outer = TrackedRes("outer", rec)) {
            try (inner = TrackedRes("inner", rec)) {
                rec.mark("body;")
            }
        }
        @Expect(rec.log, "body;close:inner;close:outer;")
    }

    @TestCase
    func multiResourceSingleTryReverseClose(): Unit {
        let rec = Recorder()
        try (r1 = TrackedRes("r1", rec), r2 = TrackedRes("r2", rec)) {
            rec.mark("body;")
        }
        @Expect(rec.log, "body;close:r2;close:r1;")
    }

    @TestCase
    func closeExceptionPropagates(): Unit {
        let rec = Recorder()
        var seen = false
        try {
            try (r = TrackedRes("E", rec, throwOnClose: true)) {
                rec.mark("body;")
            }
        } catch (e: IllegalStateException) {
            seen = e.toString().contains("close-failed-E")
        }
        @Expect(seen, true)
    }

    @TestCase
    func bodyExceptionWinsOverCloseException(): Unit {
        let rec = Recorder()
        var outcome = "?"
        try {
            try (r = TrackedRes("E2", rec, throwOnClose: true)) {
                throw IllegalArgumentException("body-fail")
            }
        } catch (e: Exception) {
            outcome = e.toString()
        }
        @Expect(outcome, "IllegalArgumentException: body-fail")
    }

    @TestCase
    func closeBeforeCatchAndFinally(): Unit {
        let rec = Recorder()
        var catchSawClosed = false
        try {
            try (r = TrackedRes("F", rec)) {
                throw IllegalArgumentException("f-body")
            }
        } catch (e: IllegalArgumentException) {
            catchSawClosed = rec.log.contains("close:F;")
        } finally {
            rec.mark("finally;")
        }
        @Expect(catchSawClosed, true)
        @Expect(rec.log, "close:F;finally;")
    }
}
