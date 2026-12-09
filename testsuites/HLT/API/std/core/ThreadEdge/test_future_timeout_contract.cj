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
import std.time.*

class Hits {
    var someHit: Int64 = 0
    var noneHit: Int64 = 0
}

func hashOfI64(v: Int64): Int64 {
    var h = DefaultHasher()
    h.write(v)
    return h.finish()
}

func hashOfU64(v: UInt64): Int64 {
    var h = DefaultHasher()
    h.write(v)
    return h.finish()
}

func hashOfBool(v: Bool): Int64 {
    var h = DefaultHasher()
    h.write(v)
    return h.finish()
}

func hashOfStr(s: String): Int64 {
    var h = DefaultHasher()
    h.write(s)
    return h.finish()
}

func probeGetTimeout(f: Future<Int64>): String {
    try {
        let v = f.get(Duration.millisecond * 50)
        return "OK ${v}"
    } catch (e: TimeoutException) {
        return "TIMEOUT"
    } catch (e: Exception) {
        return "OTHER ${e}"
    }
}

@Test
class TestFutureTimeoutContract {
    @TestCase
    func getTimeoutThrowsAndDoesNotCancel(): Unit {
        let f = spawn {
            sleep(Duration.second)
            return 42
        }
        @Expect(f.tryGet().isNone(), true)
        let t0 = MonoTime.now()
        @Expect(probeGetTimeout(f), "TIMEOUT")
        let elapsed = MonoTime.now() - t0
        @Expect(elapsed >= Duration.millisecond * 40, true)
        @Expect(elapsed < Duration.millisecond * 500, true)
        @Expect(f.get(), 42)
        @Expect(f.tryGet().getOrThrow(), 42)
    }

    @TestCase
    func taskExceptionRethrownThroughGet(): Unit {
        let f = spawn {
            sleep(Duration.millisecond * 200)
            throw IllegalArgumentException("boom")
        }
        var rethrown = false
        try {
            f.get(Duration.second)
        } catch (e: IllegalArgumentException) {
            rethrown = e.message.contains("boom")
        }
        @Expect(rethrown, true)
    }

    @TestCase
    func getZeroOnCompletedReturnsImmediately(): Unit {
        let f = spawn { 7 }
        @Expect(f.get(), 7)
        @Expect(f.get(Duration.Zero), 7)
    }

    @TestCase
    func ifSomeIfNoneSingleSide(): Unit {
        let hits = Hits()
        ifSome(Some(9), { v => hits.someHit = v })
        ifNone(None<Int64>, { => hits.noneHit = -1 })
        @Expect(hits.someHit, 9)
        @Expect(hits.noneHit, -1)
        ifSome(None<Int64>, { v => hits.someHit = 99 })
        ifNone(Some(8), { => hits.noneHit = 99 })
        @Expect(hits.someHit, 9)
        @Expect(hits.noneHit, -1)
    }

    @TestCase
    func optionFlattenAndHashTransparency(): Unit {
        let nested: Option<Option<Int64>> = Some(Some(1))
        @Expect(nested.flatten().getOrThrow(), 1)
        let someNone: Option<Option<Int64>> = Some(None<Int64>)
        @Expect(someNone.flatten().isNone(), true)
        let noneOuter: Option<Option<Int64>> = None<Option<Int64>>
        @Expect(noneOuter.flatten().isNone(), true)
        @Expect(Some(1).hashCode(), 1.hashCode())
        @Expect(Some(1).hashCode(), Some(1).hashCode())
    }

    @TestCase
    func defaultHasherEqualValuesEqualHash(): Unit {
        @Expect(hashOfStr("abc"), hashOfStr("abc"))
        @Expect(hashOfI64(42), hashOfI64(42))
        @Expect(hashOfI64(-1), hashOfU64(18446744073709551615))
        @Expect(hashOfBool(true), hashOfI64(1))
    }
}
