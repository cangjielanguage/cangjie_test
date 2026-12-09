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

import std.io.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
class TestByteBufferExtremeArgs {
    @TestCase
    func extremeSeekDoesNotChangeLength(): Unit {
        let bb = ByteBuffer("AB".toArray())
        try {
            let _ = bb.seek(SeekPosition.Begin(Int64.Max))
        } catch (e: Exception) {
        }
        try {
            let _ = bb.seek(SeekPosition.End(Int64.Max))
        } catch (e: Exception) {
        }
        try {
            let _ = bb.seek(SeekPosition.Current(Int64.Min))
        } catch (e: Exception) {
        }
        @Expect(bb.length, 2)
    }

    @TestCase
    func redSeekExtremePastEndReadByteNone(): Unit {
        let bb = ByteBuffer("AB".toArray())
        let _ = bb.seek(SeekPosition.Begin(Int64.Max))
        var gotNone = false
        try {
            let b = bb.readByte()
            if (b == None) {
                gotNone = true
            }
        } catch (e: Exception) {
        }
        @Expect(gotNone, true)
    }

    @TestCase
    func redSeekAnchorFamilyConsistency(): Unit {
        let b1 = ByteBuffer("AB".toArray())
        var beginThrew = false
        try {
            let _ = b1.seek(SeekPosition.Begin(Int64.Max))
        } catch (e: Exception) {
            beginThrew = true
        }
        let b2 = ByteBuffer("AB".toArray())
        var endThrew = false
        try {
            let _ = b2.seek(SeekPosition.End(Int64.Max))
        } catch (e: Exception) {
            endThrew = true
        }
        @Assert(beginThrew == endThrew)
    }

    @TestCase
    func setLengthNegativeThrowsIae(): Unit {
        let bb = ByteBuffer("KEEP".toArray())
        var threwIae = false
        try {
            bb.setLength(-1)
        } catch (e: IllegalArgumentException) {
            threwIae = true
        }
        @Expect(threwIae, true)
        @Assert(bb.length == 4 && bb.position == 0)
    }

    @TestCase
    func seekCurrentNegativeThrows(): Unit {
        let bb = ByteBuffer("AB".toArray())
        var threw = false
        try {
            let _ = bb.seek(SeekPosition.Current(-100))
        } catch (e: IOException) {
            threw = true
        }
        @Expect(threw, true)
    }
}
