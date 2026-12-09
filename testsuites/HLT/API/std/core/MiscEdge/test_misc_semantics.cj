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

func opBox(v: Box<Int64>): Box<Int64> { return v }

func asInt64Fail(v: Any): Int64 {
    return (v as Int64).getOrThrow()
}

@Test
class TestMiscSemantics {
    @TestCase
    func zeroValueBasics(): Unit {
        @Expect(unsafe { zeroValue<Int64>() }, 0)
        @Expect(unsafe { zeroValue<Bool>() }, false)
        @Expect(unsafe { zeroValue<Float64>() }.toString(), "0.000000")
        @Expect(unsafe { zeroValue<UInt8>() }, 0u8)
    }

    @TestCase
    func zeroValueStringAndDuration(): Unit {
        let zs = unsafe { zeroValue<String>() }
        @Expect(zs.size, 0)
        @Expect(zs.toString(), "")
        @Expect(unsafe { zeroValue<Duration>() }.toString(), "0s")
    }

    @TestCase
    func zeroValueOptionIsSomeZero(): Unit {
        @Expect(unsafe { zeroValue<Option<Int64>>() }.isSome(), true)
        @Expect(unsafe { zeroValue<Option<Int64>>() }.getOrThrow(), 0)
    }

    @TestCase
    func zeroValueCompositesNoThrow(): Unit {
        @Expect(probeMisc({ => let _ = unsafe { zeroValue<Unit>() } }), "NO-THROW")
        @Expect(probeMisc({ => let _ = unsafe { zeroValue<Array<Int64>>() } }), "NO-THROW")
        @Expect(probeMisc({ => let _ = unsafe { zeroValue<StringBuilder>() } }), "NO-THROW")
        @Expect(probeMisc({ => let _ = unsafe { zeroValue<Array<Box<Int64>>>() } }), "NO-THROW")
    }

    @TestCase
    func boxValueEquality(): Unit {
        let b1 = opBox(Box(42))
        let b2 = opBox(Box(42))
        @Expect(b1.value, 42)
        @Expect(b1 == b2, true)
        @Expect(refEq(b1, b2), false)
        @Expect(b1.toString(), "42")
    }

    @TestCase
    func anyRequiresCastForToString(): Unit {
        let anys: Array<Any> = [1, "str", 3.14, true]
        @Expect(anys.size, 4)
        @Expect(anys[0] is Int64, true)
        @Expect(anys[1] is String, true)
        @Expect((anys[0] as Int64).getOrThrow(), 1)
        @Expect((anys[0] as ToString).getOrThrow().toString(), "1")
        @Expect((anys[1] as ToString).getOrThrow().toString(), "str")
    }

    @TestCase
    func asFailureReturnsNone(): Unit {
        let anys: Array<Any> = ["str"]
        @Expect((anys[0] as Int64).isNone(), true)
        @AssertThrows[NoneValueException](asInt64Fail(anys[0]))
    }

    @TestCase
    func unitRepresentation(): Unit {
        let u: Unit = ()
        @Expect(u.toString(), "()")
        @Expect(u.hashCode(), 0)
    }
}

func probeMisc(body: () -> Unit): String {
    try {
        body()
        return "NO-THROW"
    } catch (e: Exception) {
        return "EX:${e.message}"
    } catch (e: Error) {
        return "ERROR ${e.toString()}"
    }
}
