/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt --experimental --enable-local-mode -o %output %f --mock=off %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args

import std.unittest.*
import std.unittest.common.*
import std.unittest.testmacro.*

@Test
class Test_TC_LMAPI_STRING_CREATE {
    // fromUtf8 copies the source bytes, later source writes stay invisible
    @TestCase
    func fromUtf8CopiesBytes(): Unit {
        let bytes: Array<UInt8> @local! = [0x41, 0xC2, 0xA2]
        let text: String @local! = String.fromUtf8(bytes)
        bytes[0] = 0x5A
        @Expect(text.size, 3)
        @Expect(text.get(1).isSome(), true)
        @Expect(text[1] == 194)
    }

    // split over a local string and fromUtf8 over a shared byte source
    @TestCase
    func splitAndSharedSource(): Unit {
        let lit: String @local! = ",A,"
        @Expect(lit.split(",").size, 3)
        let src: Array<UInt8> @local! = [0x61, 0x62]
        let shared: Array<UInt8> @local? = src
        let text2: String @local! = String.fromUtf8(shared)
        @Expect(String(text2) == "ab")
    }

    // constraint: invalid UTF-8 raises IllegalArgumentException
    @TestCase
    func badUtf8Constraint(): Unit {
        let bad: Array<UInt8> @local! = [0xFF, 0xFE]
        var e = @ExpectThrows[IllegalArgumentException](String.fromUtf8(bad))
        @Expect(e?.message, Some("Invalid UTF-8: byte '255' at index '0' is not a valid UTF-8 leading byte."))
    }
}
