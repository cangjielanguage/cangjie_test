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

func strOfPk(b: Array<Byte>): String {
    String.fromUtf8(b)
}

func bytesEqPk(a: Array<Byte>, b: Array<Byte>): Bool {
    if (a.size != b.size) {
        return false
    }
    for (i in 0..a.size) {
        if (a[i] != b[i]) {
            return false
        }
    }
    true
}

func drainBisPk(s: BufferedInputStream<ByteBuffer>): String {
    var acc = ArrayList<Byte>()
    while (true) {
        let buf = Array<Byte>(16, repeat: 0)
        let k = s.read(buf)
        if (k == 0) {
            break
        }
        for (i in 0..k) {
            acc.add(buf[i])
        }
    }
    strOfPk(acc.toArray())
}

class CountingSrcPk <: InputStream & Seekable {
    let data: Array<Byte>
    public var pos: Int64 = 0
    public var calls: Int64 = 0
    init(data: Array<Byte>) {
        this.data = data
    }
    public func read(buffer: Array<Byte>): Int64 {
        calls += 1
        var n = data.size - pos
        if (n > buffer.size) {
            n = buffer.size
        }
        if (n < 0) {
            n = 0
        }
        for (i in 0..n) {
            buffer[i] = data[pos + i]
        }
        pos += n
        n
    }
    public prop position: Int64 {
        get() { pos }
    }
    public prop remainLength: Int64 {
        get() {
            let r = data.size - pos
            if (r < 0) {
                0
            } else {
                r
            }
        }
    }
    public func seek(sp: SeekPosition): Int64 {
        match (sp) {
            case Begin(d) => pos = d
            case Current(d) => pos += d
            case End(d) => pos = data.size + d
        }
        pos
    }
}

@Test
class TestBisSeekPeekContract {
    @TestCase
    func redBisPeekRoundTripNonDestructive(): Unit {
        let corpus = "ABCDEFGH".toArray()
        let bis = BufferedInputStream(ByteBuffer(corpus), 8)
        let _ = bis.read(Array<Byte>(1, repeat: 0))
        let saved = bis.seek(SeekPosition.Current(0))
        let _ = bis.read(Array<Byte>(2, repeat: 0))
        let _ = bis.seek(SeekPosition.Begin(saved))
        @Expect(drainBisPk(bis), "BCDEFGH")
    }

    @TestCase
    func bbPeekRoundTripNonDestructive(): Unit {
        let corpus = "ABCDEFGH".toArray()
        let bb = ByteBuffer(corpus)
        let _ = bb.read(Array<Byte>(3, repeat: 0))
        let saved = bb.seek(SeekPosition.Current(0))
        @Expect(saved, 3)
        let _ = bb.read(Array<Byte>(2, repeat: 0))
        let _ = bb.seek(SeekPosition.Begin(saved))
        var acc = ArrayList<Byte>()
        while (true) {
            let buf = Array<Byte>(16, repeat: 0)
            let k = bb.read(buf)
            if (k == 0) {
                break
            }
            for (i in 0..k) {
                acc.add(buf[i])
            }
        }
        @Expect(strOfPk(acc.toArray()), "DEFGH")
    }

    @TestCase
    func exhaustedRewindRestoresFullCorpus(): Unit {
        let corpus = "REWIND-ME".toArray()
        let bb = ByteBuffer(corpus)
        while (bb.read(Array<Byte>(4, repeat: 0)) > 0) {}
        @Expect(bb.read(Array<Byte>(2, repeat: 0)), 0)
        let _ = bb.seek(SeekPosition.Begin(0))
        var acc = ArrayList<Byte>()
        while (true) {
            let buf = Array<Byte>(16, repeat: 0)
            let k = bb.read(buf)
            if (k == 0) {
                break
            }
            for (i in 0..k) {
                acc.add(buf[i])
            }
        }
        @Expect(strOfPk(acc.toArray()), "REWIND-ME")

        let bis = BufferedInputStream(ByteBuffer(corpus), 3)
        while (bis.read(Array<Byte>(4, repeat: 0)) > 0) {}
        @Expect(bis.read(Array<Byte>(2, repeat: 0)), 0)
        let _ = bis.seek(SeekPosition.Begin(0))
        @Expect(drainBisPk(bis), "REWIND-ME")
    }

    @TestCase
    func utf8ExactNReassembly(): Unit {
        let corpus = "a你b😀c".toArray()
        let bis = BufferedInputStream(ByteBuffer(corpus), 2)
        var acc = ArrayList<Byte>()
        while (true) {
            let one = Array<Byte>(1, repeat: 0)
            let k = bis.read(one)
            if (k == 0) {
                break
            }
            acc.add(one[0])
        }
        @Assert(bytesEqPk(acc.toArray(), corpus))

        let bis2 = BufferedInputStream(ByteBuffer(corpus), 2)
        let five = Array<Byte>(5, repeat: 0)
        @Expect(bis2.read(five), 5)
        @Expect(drainBisPk(bis2), strOfPk(corpus.slice(5, corpus.size - 5)))
    }


    @TestCase
    func readEmptyAtEofReturnsZero(): Unit {
        let bis = BufferedInputStream(ByteBuffer("AB".toArray()), 4)
        while (bis.read(Array<Byte>(2, repeat: 0)) > 0) {}
        @Expect(bis.read(Array<Byte>()), 0)
    }

    @TestCase
    func readEmptyMidStreamThrows(): Unit {
        let bis = BufferedInputStream(ByteBuffer("ABCDEFGH".toArray()), 4)
        var threw = false
        try {
            let _ = bis.read(Array<Byte>())
        } catch (e: IllegalArgumentException) {
            threw = true
        }
        @Expect(threw, true)
    }

    @TestCase
    func readEmptyWithPendingThrows(): Unit {
        let bis = BufferedInputStream(ByteBuffer("ABCDEFGH".toArray()), 4)
        let _ = bis.read(Array<Byte>(1, repeat: 0))
        var threw = false
        try {
            let _ = bis.read(Array<Byte>())
        } catch (e: IllegalArgumentException) {
            threw = true
        }
        @Expect(threw, true)
    }


    @TestCase
    func eofCachedNoFurtherSourceCalls(): Unit {
        let src = CountingSrcPk("ABCDEFGH".toArray())
        let bis = BufferedInputStream(src, 4)
        while (bis.read(Array<Byte>(4, repeat: 0)) > 0) {}
        let callsAtEof = src.calls
        let _ = bis.read(Array<Byte>(4, repeat: 0))
        let _ = bis.readByte()
        @Expect(src.calls, callsAtEof)
    }

    @TestCase
    func seekReprobesSourceOnce(): Unit {
        let src = CountingSrcPk("ABCDEFGH".toArray())
        let bis = BufferedInputStream(src, 4)
        let _ = bis.seek(SeekPosition.Begin(2))
        let before = src.calls
        let _ = bis.read(Array<Byte>(2, repeat: 0))
        @Expect(src.calls, before + 1)
    }
}
