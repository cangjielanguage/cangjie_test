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
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

func strOfS5(b: Array<Byte>): String {
    String.fromUtf8(b)
}

func drainS5(s: BufferedInputStream<ByteBuffer>): String {
    var acc = ArrayList<Byte>()
    while (true) {
        let b = Array<Byte>(8, repeat: 0)
        let k = s.read(b)
        if (k == 0) {
            break
        }
        for (i in 0..k) {
            acc.add(b[i])
        }
    }
    strOfS5(acc.toArray())
}

@Test
class TestBisSeekResetMatrix {
    @TestCase
    func resetThenSeekBegin(): Unit {
        let bis = BufferedInputStream(ByteBuffer("AAAA".toArray()), 4)
        bis.read(Array<Byte>(2, repeat: 0))
        bis.reset(ByteBuffer("0123456789".toArray()))
        bis.seek(SeekPosition.Begin(3))
        @Expect(drainS5(bis), "3456789")
    }

    @TestCase
    func seekThenResetRewindsToNewSource(): Unit {
        let bis = BufferedInputStream(ByteBuffer("AAAA".toArray()), 4)
        bis.read(Array<Byte>(2, repeat: 0))
        bis.seek(SeekPosition.Begin(2))
        bis.reset(ByteBuffer("CCCC".toArray()))
        @Expect(drainS5(bis), "CCCC")
    }

    @TestCase
    func selfResetDoesNotRewindSource(): Unit {
        let a = ByteBuffer("0123456789".toArray())
        let bis = BufferedInputStream(a, 4)
        bis.read(Array<Byte>(5, repeat: 0))
        bis.reset(a)
        @Expect(drainS5(bis), "89")
    }

    @TestCase
    func resetDelegatesPropsToNewUnderlying(): Unit {
        let bis = BufferedInputStream(ByteBuffer("AAAA".toArray()), 4)
        bis.read(Array<Byte>(2, repeat: 0))
        bis.reset(ByteBuffer("0123456789".toArray()))
        @Expect(bis.position, 0)
        @Expect(bis.length, 10)
        @Expect(bis.remainLength, 10)
    }

    @TestCase
    func resetToShorterSourceNoStale(): Unit {
        let bis = BufferedInputStream(ByteBuffer("0123456789".toArray()), 4)
        bis.read(Array<Byte>(6, repeat: 0))
        bis.reset(ByteBuffer("ZZ".toArray()))
        @Expect(drainS5(bis), "ZZ")
    }

    @TestCase
    func sequentialResets(): Unit {
        let bis = BufferedInputStream(ByteBuffer("AAAA".toArray()), 4)
        bis.reset(ByteBuffer("BB".toArray()))
        @Expect(drainS5(bis), "BB")
        bis.reset(ByteBuffer("CCC".toArray()))
        @Expect(drainS5(bis), "CCC")
        bis.reset(ByteBuffer("DDDD".toArray()))
        @Expect(drainS5(bis), "DDDD")
    }

    @TestCase
    func resetThenSeekCurrent(): Unit {
        let bis = BufferedInputStream(ByteBuffer("AAAA".toArray()), 4)
        bis.read(Array<Byte>(2, repeat: 0))
        bis.reset(ByteBuffer("0123456789".toArray()))
        let r = bis.seek(SeekPosition.Current(4))
        @Expect(r, 4)
        @Expect(drainS5(bis), "456789")
    }

    @TestCase
    func bosResetThenAppendOnNewTarget(): Unit {
        let old = ByteBuffer()
        let new = ByteBuffer()
        let bos = BufferedOutputStream(old, 64)
        bos.write("aa".toArray())
        bos.flush()
        bos.reset(new)
        bos.write("bb".toArray())
        bos.flush()
        @Expect(strOfS5(readToEnd(new)), "bb")
        @Expect(strOfS5(old.bytes()), "aa")
    }
}
