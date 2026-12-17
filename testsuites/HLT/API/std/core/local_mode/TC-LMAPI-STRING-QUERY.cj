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
class Test_TC_LMAPI_STRING_QUERY {
    // size, get and subscript expose the UTF-8 byte view
    @TestCase
    func sizeAndGetQueries(): Unit {
        let text: String @local! = "Hello"
        @Expect(text.size, 5)
        @Expect(text.get(0).isSome(), true)
        @Expect(text.get(9).isNone(), true)
        @Expect(text[1], 101)
        @Expect(text.isEmpty(), false)
    }

    // emptiness and ASCII classification over local strings
    @TestCase
    func emptyAndAsciiClassification(): Unit {
        let empty: String @local! = ""
        @Expect(empty.isEmpty(), true)
        let ascii: String @local! = "abc 123"
        @Expect(ascii.isAscii(), true)
        let wide: String @local! = "\u{4F60}\u{597D}"
        @Expect(wide.isAscii(), false)
        @Expect(" \t ".isAsciiBlank(), true)
    }

    // prefix, suffix and substring searches
    @TestCase
    func prefixSuffixContains(): Unit {
        let text: String @local! = "Hello"
        @Expect(text.startsWith("He"), true)
        @Expect(text.endsWith("lo"), true)
        @Expect(text.contains("ell"), true)
        @Expect(text.contains("xyz"), false)
    }

    // compare, equality and hashing over local strings
    @TestCase
    func compareAndEquality(): Unit {
        let text: String @local! = "Hello"
        @Expect("ABC".equalsIgnoreAsciiCase("abc"), true)
        let isEq = match (text.compare("Hello")) { case Ordering.EQ => true; case _ => false }
        @Expect(isEq, true)
        let isGt = match (text.compare("Hell")) { case Ordering.GT => true; case _ => false }
        @Expect(isGt, true)
        @Expect(text == "Hello")
        @Expect(text != "World", true)
        let other: String @local! = "Hello"
        @Expect(text.hashCode() == other.hashCode())
    }
}
