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
class TestStringByteSemantics {
    @TestCase
    func subscriptReturnsByte(): Unit {
        let cjk = "中文a"
        let b0: UInt8 = cjk[0]
        @Expect(b0, 228u8)
        @Expect("hello"[0], 104u8)
    }

    @TestCase
    func getReturnsOptionByte(): Unit {
        let cjk = "中文a"
        let g0 = cjk.get(0)
        @Expect(g0.isSome(), true)
        @Expect(g0.getOrThrow(), 228u8)
        @Expect(cjk.get(7).isNone(), true)
        @Expect(cjk.get(-1).isNone(), true)
    }

    @TestCase
    func subscriptBeyondThrowsWithMessage(): Unit {
        let cjk = "中文a"
        let e = @AssertThrows[IndexOutOfBoundsException](cjk[7])
        @Expect(e.message.contains("The length of the string is 7"), true)
        let e2 = @AssertThrows[IndexOutOfBoundsException](cjk[-1])
        @Expect(e2.message.contains("The length of the string is 7"), true)
    }

    @TestCase
    func iteratorYieldsBytes(): Unit {
        let cjk = "中文a"
        let it = cjk.iterator()
        @Expect(it.next().getOrThrow(), 228u8)
        @Expect(cjk.toArray().size, 7)
    }

    @TestCase
    func nonAsciiSizeBytesVsRunes(): Unit {
        let cjk = "中文a"
        @Expect(cjk.size, 7)
        @Expect(cjk.toRuneArray().size, 3)
    }

    @TestCase
    func sliceOnCodepointBoundary(): Unit {
        let cjk = "中文a"
        @Expect(cjk[0..3], "中")
        @Expect(cjk[3..6], "文")
        @Expect("abc"[0..0], "")
    }

    @TestCase
    func sliceCrossingCodepointThrows(): Unit {
        let cjk = "中文a"
        let e = @AssertThrows[IllegalArgumentException](cjk[0..1])
        @Expect(e.message.contains("code point boundary"), true)
    }

    @TestCase
    func sliceBeyondBoundThrows(): Unit {
        let e = @AssertThrows[IndexOutOfBoundsException]("abc"[0..5])
        @Expect(e.message.contains("Invalid range"), true)
    }
}
