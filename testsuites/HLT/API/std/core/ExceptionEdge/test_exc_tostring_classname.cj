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

func probeS(body: () -> Unit): String {
    try {
        body()
        return "NO-THROW"
    } catch (e: Exception) {
        return e.toString()
    } catch (e: Error) {
        return "ERROR ${e.toString()}"
    }
}

func probeD(body: () -> Duration): String {
    try {
        return "THROW-DYN ${body().toString()}"
    } catch (e: Exception) {
        return "THROW ${e.toString()}"
    } catch (e: Error) {
        return "ERROR ${e.toString()}"
    }
}

func smallArr(): Array<Int64> {
    return Array<Int64>(1, repeat: 0)
}

func maxI(): Int64 {
    return 0x7FFF_FFFF_FFFF_FFFF
}

func negOne(): Int64 {
    return -1
}

func zero(): Int64 {
    return 0
}

@Test
class TestExceptionToStringClassname {
    @TestCase
    func durationOverflowClassnameRedPin(): Unit {
        let s = probeD({ => Duration.Max + Duration.nanosecond })
        @Expect(s.startsWith("THROW"), true)
        @Expect(s.contains("OverflowException"), true)
    }

    @TestCase
    func int64OverflowClassname(): Unit {
        let s = probeS({ => let x = maxI(); let _ = x + 1 })
        @Expect(s.contains("OverflowException"), true)
    }

    @TestCase
    func otherRuntimePaths(): Unit {
        let a = smallArr()
        @Expect(probeS({ => let _ = a[5] }).contains("IndexOutOfBoundsException"), true)
        @Expect(probeS({ => let x = 1; let _ = x << negOne() }).contains("ArithmeticException"), true)
        @Expect(probeS({ => let y = zero(); let _ = 5 / y }).contains("ArithmeticException"), true)
    }

    @TestCase
    func directConstructionCorrect(): Unit {
        @Expect(OverflowException("x").toString(), "OverflowException: x")
    }
}
