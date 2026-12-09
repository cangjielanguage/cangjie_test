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

func pr(body: () -> Rune): String {
    try {
        let v = body()
        return "OK u=${v.position()}"
    } catch (e: OverflowException) {
        return "OV"
    } catch (e: Exception) {
        return "EX"
    }
}

@Test
class TestRuneEdge {
    let a = r'a'

    @TestCase
    func nextArithmetic(): Unit {
        @Expect(a.next(1) == opRb(), true)
        @Expect(a.position(), 97)
        let rmax = a.next(0x10FFFF - 97)
        @Expect(rmax.position(), 0x10FFFF)
    }

    @TestCase
    func nextBeyondBoundsThrows(): Unit {
        @Expect(pr({ => a.next(0x10FFFF - 97).next(1) }), "OV")
        @Expect(pr({ => a.next(-97).next(-1) }), "OV")
        @Expect(pr({ => a.next(-98) }), "OV")
    }

    @TestCase
    func surrogateRejected(): Unit {
        @Expect(pr({ => a.next(0xD800 - 97) }), "OV")
        @Expect(pr({ => a.next(0xD800 - 97).next(1) }), "OV")
        @Expect(pr({ => a.next(0xDFFF - 97) }), "OV")
    }

    @TestCase
    func zeroCodePointConstructible(): Unit {
        let nul = a.next(-97)
        @Expect(nul.position(), 0)
        @Expect(nul.toString().size, 1)
        @Expect(nul.hashCode(), 0)
    }

    @TestCase
    func positionAndHash(): Unit {
        @Expect(r'中'.position(), 20013)
        @Expect(r'中'.hashCode(), 20013)
    }

    @TestCase
    func utf8SizeAndIntoUtf8Array(): Unit {
        @Expect(Rune.utf8Size(r'a'), 1)
        @Expect(Rune.utf8Size(r'中'), 3)
        @Expect(Rune.utf8Size(r'a'.next(0x1F600 - 97)), 4)
        let arr = Array<UInt8>(4, { i => 0u8 })
        @Expect(Rune.intoUtf8Array(r'中', arr, 0), 3)
        @Expect(arr[0] == 0xE4u8 && arr[1] == 0xB8u8 && arr[2] == 0xADu8, true)
        @Expect(Rune.intoUtf8Array(r'a'.next(0x1F600 - 97), arr, 0), 4)
    }

    @TestCase
    func asciiFamily(): Unit {
        @Expect(a.isAscii(), true)
        @Expect(a.isAsciiLetter(), true)
        @Expect(a.isAsciiLowerCase(), true)
        @Expect(r'中'.isAscii(), false)
        @Expect(a.toAsciiUpperCase(), r'A')
    }

    @TestCase
    func compareOps(): Unit {
        @Expect(a < r'z', true)
        @Expect(r'中' > r'a', true)
        @Expect(a == a, true)
        @Expect(a != r'z', true)
        @Expect(a.compare(r'z') == Ordering.LT, true)
    }
}

func opRb(): Rune { return r'b' }
