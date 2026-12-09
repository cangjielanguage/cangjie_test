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

func deepRecursion(n: Int64): Int64 {
    if (n <= 0) { return 0 }
    return 1 + deepRecursion(n - 1)
}

func probeExc(body: () -> Unit): String {
    try {
        body()
        return "NO-THROW"
    } catch (e: Exception) {
        return "EX:${e.message}"
    } catch (e: Error) {
        return "ERROR ${e.toString()}"
    }
}

func finallyOverrideReturn(): Int64 {
    try {
        return 1
    } finally {
        return 2
    }
}

func finallyThrowSwallows(): String {
    try {
        throw IllegalArgumentException("orig")
    } catch (e: IllegalArgumentException) {
        return "caught"
    } finally {
        throw IllegalStateException("finally-throws")
    }
}

func causeChain(): String {
    let ex = IllegalStateException("outer")
    ex.causedBy = IllegalArgumentException("inner")
    try {
        throw ex
    } catch (e: IllegalStateException) {
        if (let Some(c) <- e.causedBy) {
            return "cause=${c.message}"
        }
        return "no-cause"
    }
}

func negativeArray(): Unit {
    let _ = Array<Int64>(-1, { i => 0i64 })
}

@When[os == "Windows"]
@Test
class TestExcSemantics {
    @TestCase
    func stackOverflowErrorCatchable(): Unit {
        @Expect(probeExc({ => let _ = deepRecursion(10000000) }).startsWith("ERROR StackOverflowError"), true)
    }

    @TestCase
    func outOfMemoryErrorCatchable(): Unit {
        @Expect(probeExc({ => let _ = Array<Int64>(9223372036854775807, { i => 0i64 }) }).startsWith("ERROR OutOfMemoryError"), true)
    }

    @TestCase
    func negativeArraySizeThrows(): Unit {
        @AssertThrows[NegativeArraySizeException](negativeArray())
    }

    @TestCase
    func finallyRunsBeforeReturn(): Unit {
        var ran = false
        func withFinally(): Int64 {
            try {
                return 1
            } finally {
                ran = true
            }
        }
        @Expect(withFinally(), 1)
        @Expect(ran, true)
    }

    @TestCase
    func finallyReturnOverrides(): Unit {
        @Expect(finallyOverrideReturn(), 2)
    }

    @TestCase
    func finallyThrowSwallowsResult(): Unit {
        @Expect(probeExc({ => let _ = finallyThrowSwallows() }), "EX:finally-throws")
    }

    @TestCase
    func catchOrderSubclassFirst(): Unit {
        try {
            throw OverflowException("ov")
        } catch (e: OverflowException) {
            @Expect(e.message, "ov")
        } catch (e: ArithmeticException) {
            @Expect(true, false)
        } catch (e: Exception) {
            @Expect(true, false)
        }
    }


    @TestCase
    func causedByChain(): Unit {
        @Expect(causeChain(), "cause=inner")
    }

    @TestCase
    func tryIsExpression(): Unit {
        let v1 = try { 42 } catch (e: Exception) { -1 }
        @Expect(v1, 42)
        let v2 = try {
            throw IllegalArgumentException("boom")
            42
        } catch (e: Exception) {
            -1
        }
        @Expect(v2, -1)
    }
}
