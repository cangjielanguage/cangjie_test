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
class Test_TC_LMAPI_STRING_TRANSFORM {
    // replace and ASCII case conversions keep the local text shape
    @TestCase
    func replaceAndCaseConversions(): Unit {
        let text: String @local! = "a-b-c"
        @Expect(String(text.replace("-", "+")) == "a+b+c")
        @Expect(String("ab cd".toAsciiTitle()) == "Ab Cd")
        @Expect(String("AbC".toAsciiLower()) == "abc")
        @Expect(String("AbC".toAsciiUpper()) == "ABC")
    }

    // ASCII trim and prefix/suffix stripping
    @TestCase
    func trimAndStrip(): Unit {
        @Expect("  hi  ".trimAscii() == "hi")
        @Expect("  hi  ".trimAsciiStart() == "hi  ")
        @Expect("  hi  ".trimAsciiEnd() == "  hi")
        @Expect("prefix_value".removePrefix("prefix_") == "value")
        @Expect("prefix_value".removePrefix("zz") == "prefix_value")
        @Expect("file.cj".removeSuffix(".cj") == "file")
    }

    // padding pads to width with the requested fill character
    @TestCase
    func padToWidth(): Unit {
        @Expect("A".padStart(3).size, 3)
        @Expect("A".padStart(3, padding: "-") == "--A")
        @Expect("A".padEnd(3, padding: ".") == "A..")
    }

    // split variants over the exclusive receiver
    @TestCase
    func splitVariants(): Unit {
        let text2: String @local! = ",A,"
        let parts: Array<String> @local! = text2.split(",")
        @Expect(parts.size, 3)
        @Expect(parts[1] == "A")
        let kept: Array<String> @local! = text2.split(",", removeEmpty: true)
        @Expect(kept.size, 1)
        let t3: String @local! = "A,B,C"
        let two: Array<String> @local! = t3.split(",", 2)
        @Expect(two.size == 2 && two[1] == "B,C")
        @Expect(t3.split(",", 0).size, 0)
    }

    // rune and byte array projections
    @TestCase
    func runeAndByteArrays(): Unit {
        let runes: String @local! = "ab"
        @Expect(runes.toRuneArray().size, 2)
        @Expect("AB".toArray().size == 2 && "AB".toArray()[0] == 65)
    }
}
