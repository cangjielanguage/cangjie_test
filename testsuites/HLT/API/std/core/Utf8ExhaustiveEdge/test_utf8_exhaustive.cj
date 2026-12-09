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

func valid1(b: UInt8): Bool { return b < 0x80u8 }

func expectValid2(l: UInt8, c: UInt8): Bool {
    if (l < 0x80u8) { return c < 0x80u8 }
    return l >= 0xC2u8 && l <= 0xDFu8 && c >= 0x80u8 && c <= 0xBFu8
}

func c1Range3Ok(l: UInt8, c1: UInt8): Bool {
    if (l == 0xE0u8) { return c1 >= 0xA0u8 && c1 <= 0xBFu8 }
    if (l >= 0xE1u8 && l <= 0xECu8) { return c1 >= 0x80u8 && c1 <= 0xBFu8 }
    if (l == 0xEDu8) { return c1 >= 0x80u8 && c1 <= 0x9Fu8 }
    if (l >= 0xEEu8 && l <= 0xEFu8) { return c1 >= 0x80u8 && c1 <= 0xBFu8 }
    return false
}

func c1Range4Ok(l: UInt8, c1: UInt8): Bool {
    if (l == 0xF0u8) { return c1 >= 0x90u8 && c1 <= 0xBFu8 }
    if (l >= 0xF1u8 && l <= 0xF3u8) { return c1 >= 0x80u8 && c1 <= 0xBFu8 }
    if (l == 0xF4u8) { return c1 >= 0x80u8 && c1 <= 0x8Fu8 }
    return false
}

@Test
class TestUtf8Exhaustive {
    @TestCase
    func oneByteExhaustive(): Unit {
        var fail = 0
        var cntValid = 0
        var b: Int64 = 0
        while (b < 256) {
            let ub = UInt8(b)
            let expect = valid1(ub)
            let got = String.checkUtf8Encoding([ub])
            if (got != expect) { fail += 1 }
            if (expect) { cntValid += 1 }
            b += 1
        }
        @Expect(fail, 0)
        @Expect(cntValid, 128)
    }

    @TestCase
    func twoByteExhaustive(): Unit {
        var fail = 0
        var cntValid = 0
        var i: Int64 = 0
        while (i < 65536) {
            let l = UInt8(i >> 8)
            let c = UInt8(i & 0xFF)
            let expect = expectValid2(l, c)
            let got = String.checkUtf8Encoding([l, c])
            if (got != expect) { fail += 1 }
            if (expect) { cntValid += 1 }
            i += 1
        }
        @Expect(fail, 0)
        @Expect(cntValid, 18304)
    }

    @TestCase
    func threeByteRuleSweep(): Unit {
        let c1s: Array<UInt8> = [0x7Fu8, 0x80u8, 0x9Fu8, 0xA0u8, 0xBFu8, 0xC0u8]
        let c2s: Array<UInt8> = [0x7Fu8, 0x80u8, 0xBFu8, 0xC0u8]
        @Expect(lead3Sweep(c1s, c2s), 0)
    }

    @TestCase
    func fourByteRuleSweep(): Unit {
        let c1s4: Array<UInt8> = [0x7Fu8, 0x80u8, 0x8Fu8, 0x90u8, 0xBFu8, 0xC0u8]
        let c2s: Array<UInt8> = [0x7Fu8, 0x80u8, 0xBFu8, 0xC0u8]
        var fail = 0
        var lead: Int64 = 0xF0
        while (lead <= 0xF4) {
            for (c1 in c1s4) {
                for (c2 in c2s) {
                    for (c3 in c2s) {
                        let l = UInt8(lead)
                        let expect = c1Range4Ok(l, c1) && c2 >= 0x80u8 && c2 <= 0xBFu8 && c3 >= 0x80u8 && c3 <= 0xBFu8
                        let got = String.checkUtf8Encoding([l, c1, c2, c3])
                        if (got != expect) { fail += 1 }
                    }
                }
            }
            lead += 1
        }
        lead = 0xF5
        while (lead <= 0xFF) {
            if (String.checkUtf8Encoding([UInt8(lead), 0x80u8, 0x80u8, 0x80u8])) { fail += 1 }
            lead += 1
        }
        @Expect(fail, 0)
    }

    @TestCase
    func truncatedSequencesInvalid(): Unit {
        @Expect(String.checkUtf8Encoding([0xE4u8]), false)
        @Expect(String.checkUtf8Encoding([0xE4u8, 0xB8u8]), false)
        @Expect(String.checkUtf8Encoding([0xE4u8, 0xB8u8, 0xADu8]), true)
        @Expect(String.checkUtf8Encoding([0xF0u8]), false)
        @Expect(String.checkUtf8Encoding([0xF0u8, 0x9Fu8]), false)
        @Expect(String.checkUtf8Encoding([0xF0u8, 0x9Fu8, 0x98u8]), false)
        @Expect(String.checkUtf8Encoding([0xF0u8, 0x9Fu8, 0x98u8, 0x80u8]), true)
    }

    @TestCase
    func valueSpotChecks(): Unit {
        @Expect(String.fromUtf8([0xC3u8, 0x80u8]) == "À", true)
        @Expect(String.fromUtf8([0xE4u8, 0xB8u8, 0xADu8]) == "中", true)
        @Expect(String.fromUtf8([0xF0u8, 0x9Fu8, 0x98u8, 0x80u8]).toRuneArray().size, 1)
    }
}

func lead3Sweep(c1s: Array<UInt8>, c2s: Array<UInt8>): Int64 {
    var fail = 0
    var lead: Int64 = 0xE0
    while (lead <= 0xEF) {
        for (c1 in c1s) {
            for (c2 in c2s) {
                let l = UInt8(lead)
                let expect = c1Range3Ok(l, c1) && c2 >= 0x80u8 && c2 <= 0xBFu8
                let got = String.checkUtf8Encoding([l, c1, c2])
                if (got != expect) { fail += 1 }
            }
        }
        lead += 1
    }
    return fail
}
