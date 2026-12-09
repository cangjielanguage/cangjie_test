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

func strOfP(b: Array<Byte>): String {
    String.fromUtf8(b)
}

@Test
class TestBufferedSeekPositions {
    @TestCase
    func bosSeekFlushesPendingFirst(): Unit {
        let out = ByteBuffer()
        let bos = BufferedOutputStream(out, 64)
        bos.write("Hello".toArray())
        @Expect(out.bytes().size, 0)
        bos.seek(SeekPosition.Current(0))
        @Expect(out.bytes().size, 5)
        @Expect(strOfP(out.bytes()), "Hello")
    }

    @TestCase
    func bosSeekNegativeThrowsExact(): Unit {
        let out = ByteBuffer()
        let bos = BufferedOutputStream(out, 8)
        var msg = ""
        try {
            bos.seek(SeekPosition.Begin(-1))
        } catch (e: IOException) {
            msg = e.message
        }
        @Expect(msg, "Failed to seek: position '-1' is before the beginning of the stream.")
    }

    @TestCase
    func bosWriteAfterSeekToLenAppends(): Unit {
        let out = ByteBuffer()
        out.write("Hello World".toArray())
        let bos = BufferedOutputStream(out, 64)
        bos.write("More".toArray())
        bos.flush()
        bos.seek(SeekPosition.Current(0))
        @Expect(out.bytes().size, 15)
        @Expect(strOfP(out.bytes()), "Hello WorldMore")
    }

    @TestCase
    func bosSeekBeginThenReadBack(): Unit {
        let out = ByteBuffer("Hello World".toArray())
        let bos = BufferedOutputStream(out, 8)
        bos.seek(SeekPosition.Begin(6))
        @Expect(strOfP(readToEnd(out)), "World")
    }

    @TestCase
    func bisRemainLengthExcludesBufferedContent(): Unit {
        let bis = BufferedInputStream(ByteBuffer("Hello World".toArray()), 4)
        @Expect(bis.remainLength, 11)
        bis.read(Array<Byte>(3, repeat: 0))
        @Expect(bis.remainLength, 7)
        @Expect(bis.length, 11)
    }
}
