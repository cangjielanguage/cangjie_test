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

func strOfA(b: Array<Byte>): String {
    String.fromUtf8(b)
}

@Test
class TestByteBufferAliasInvalidation {
    @TestCase
    func aliasSurvivesWriteWithoutRealloc(): Unit {
        let bb = ByteBuffer(16)
        bb.write("abcdef".toArray())
        let slice = bb.bytes()
        slice[0] = 88
        @Expect(bb.bytes()[0], 88)
        bb.write("N".toArray())
        let slice2 = bb.bytes()
        slice2[0] = 77
        @Expect(bb.bytes()[0], 77)
    }

    @TestCase
    func reallocatingWriteDetachesSlice(): Unit {
        let bb = ByteBuffer("abcdef".toArray())
        let slice = bb.bytes()
        bb.write("N".toArray())
        slice[0] = 77
        @Expect(bb.bytes()[0], 97)
        @Expect(strOfA(bb.bytes()), "abcdefN")
    }

    @TestCase
    func aliasSurvivesSeek(): Unit {
        let bb = ByteBuffer("abcdef".toArray())
        let slice = bb.bytes()
        bb.seek(SeekPosition.Begin(2))
        slice[0] = 88
        bb.seek(SeekPosition.Begin(0))
        @Expect(bb.bytes()[0], 88)
    }

    @TestCase
    func aliasSurvivesRead(): Unit {
        let bb = ByteBuffer("abcdef".toArray())
        let slice = bb.bytes()
        bb.read(Array<Byte>(2, repeat: 0))
        slice[2] = 89
        @Expect(bb.bytes()[0], 89)
    }

    @TestCase
    func aliasSurvivesSetLength(): Unit {
        let bb = ByteBuffer("abcdef".toArray())
        let slice = bb.bytes()
        bb.setLength(3)
        slice[1] = 91
        @Expect(bb.bytes().size, 3)
        @Expect(bb.bytes()[1], 91)
    }

    @TestCase
    func clearCutsAlias(): Unit {
        let bb = ByteBuffer("abcdef".toArray())
        let slice = bb.bytes()
        bb.clear()
        var affects = false
        var threw = false
        try {
            slice[0] = 90
            affects = bb.bytes().size > 0 && bb.bytes()[0] == 90
        } catch (e: Exception) {
            threw = true
        }
        @Expect(bb.bytes().size, 0)
        @Expect(affects, false)
    }

    @TestCase
    func cloneIsIndependent(): Unit {
        let bb = ByteBuffer("abcdef".toArray())
        let slice = bb.bytes()
        let cloned = bb.clone()
        slice[0] = 92
        @Expect(bb.bytes()[0], 92)
        @Expect(cloned.bytes()[0], 97)
    }

    @TestCase
    func sliceIsUnreadOnlyWindow(): Unit {
        let bb = ByteBuffer("abcdef".toArray())
        @Expect(bb.bytes().size, 6)
        bb.read(Array<Byte>(2, repeat: 0))
        @Expect(bb.bytes().size, 4)
        @Expect(strOfA(bb.bytes()), "cdef")
    }
}
