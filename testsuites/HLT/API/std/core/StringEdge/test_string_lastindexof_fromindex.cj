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
class TestStringLastIndexOfFromIndex {
    let hay: String = "Hello, Hello, 中文"

    @TestCase
    func noFromIndexLastOccurrence(): Unit {
        @Expect(hay.lastIndexOf("Hello").getOrThrow(), 7)
        @Expect(hay.lastIndexOf("中文").getOrThrow(), 14)
        @Expect(hay.lastIndexOf("World").isNone(), true)
        @Expect("hello world hello".lastIndexOf("hello").getOrThrow(), 12)
        @Expect("ab".lastIndexOf("abc").isNone(), true)
    }

    @TestCase
    func fromIndexSemanticsIsGreaterEqual(): Unit {
        @Expect(hay.lastIndexOf("Hello", 6).getOrThrow(), 7)
        @Expect(hay.lastIndexOf("Hello", 0).getOrThrow(), 7)
        @Expect(hay.lastIndexOf("Hello", 7).getOrThrow(), 7)
        @Expect(hay.lastIndexOf("Hello", -5).getOrThrow(), 7)
        @Expect(hay.lastIndexOf("Hello", 12).isNone(), true)
        @Expect(hay.lastIndexOf("Hello", 100).isNone(), true)
        @Expect(hay.lastIndexOf("llo", 6).getOrThrow(), 9)
    }

    @TestCase
    func emptyNeedleBehavior(): Unit {
        @Expect("abc".lastIndexOf("").getOrThrow(), 3)
        @Expect("".lastIndexOf("").getOrThrow(), 0)
        @Expect("abc".lastIndexOf("", 5).isNone(), true)
        @Expect("abc".lastIndexOf("", 0).getOrThrow(), 3)
        @Expect("abc".lastIndexOf("", -1).getOrThrow(), 3)
        @Expect("".lastIndexOf("", 5).isNone(), true)
    }

    @TestCase
    func byteVariant(): Unit {
        @Expect("Hello, 中文".lastIndexOf(108u8).getOrThrow(), 3)
        @Expect("Hello, 中文".lastIndexOf(228u8).getOrThrow(), 7)
        @Expect("Hello".lastIndexOf(122u8).isNone(), true)
        @Expect("Hello".lastIndexOf(108u8, 2).getOrThrow(), 3)
    }

    @TestCase
    func arrayCrossTypeConsistency(): Unit {
        let arr = [1, 2, 3, 2, 1]
        @Expect(arr.lastIndexOf(2, 2).getOrThrow(), 3)
        @Expect(arr.lastIndexOf(2).getOrThrow(), 3)
        @Expect(arr.indexOf(2, 3).getOrThrow(), 3)
        @Expect(arr.indexOf(2, -1).getOrThrow(), 1)
        @Expect(arr.indexOf(2, 99).isNone(), true)
        @Expect("hello world hello".indexOf("hello", -1).getOrThrow(), 0)
        @Expect("hello world hello".indexOf("hello", 17).isNone(), true)
    }
}
