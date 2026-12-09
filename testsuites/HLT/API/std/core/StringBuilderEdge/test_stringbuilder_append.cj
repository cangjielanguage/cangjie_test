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

@Test
class TestStringBuilderAppend {
    @TestCase
    func appendAllOverloads(): Unit {
        let sb = StringBuilder()
        sb.append("core")
        sb.append('-')
        sb.append(42)
        sb.append(314i16)
        sb.append(27u8)
        sb.append(true)
        sb.append(0.25f64)
        sb.append(r'界')
        @Expect(sb.toString(), "core-4231427true0.250000界")
    }

    @TestCase
    func appendGenericToString(): Unit {
        let sb = StringBuilder()
        sb.append<Int64>(7)
        @Expect(sb.toString(), "7")
    }

    @TestCase
    func appendStringBuilderAndUtf8(): Unit {
        let a = StringBuilder()
        a.append("ab")
        let b = StringBuilder()
        b.append(a)
        b.appendFromUtf8([0xE4u8, 0xB8u8, 0xADu8])
        @Expect(b.toString(), "ab中")
    }

    @TestCase
    func emptyToStringAndClear(): Unit {
        let sb = StringBuilder()
        @Expect(sb.toString(), "")
        sb.append("x")
        @Expect(sb.toString(), "x")
    }

    @TestCase
    func appendNullTerminatedCapacityReuse(): Unit {
        let sb = StringBuilder("start")
        sb.append("end")
        @Expect(sb.toString(), "startend")
        @Expect(sb.toString(), "startend")
    }
}
