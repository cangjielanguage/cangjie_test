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

func linesOf17(sr: StringReader<ByteBuffer>): ArrayList<String> {
    let acc = ArrayList<String>()
    var guard = 0
    while (guard < 2000) {
        guard += 1
        let l = sr.readln()
        if (let Some(v) <- l) {
            acc.add(v)
        } else {
            break
        }
    }
    acc
}

func toks17(a: ArrayList<String>): String {
    var sb = "["
    for (i in 0..a.size) {
        sb += "\"${a[i]}\""
        if (i + 1 < a.size) {
            sb += ","
        }
    }
    sb += "]"
    sb
}

func shape17(body: () -> Unit): String {
    try {
        body()
        return "NO-THROW"
    } catch (e: Exception) {
        return "THROW|${e.message}"
    }
}

@Test
class TestSrSeekFace {
    @TestCase
    func seekBeginRereadsFully(): Unit {
        let sr = StringReader(ByteBuffer("aaa\nbbb\nccc\n".toArray()))
        let first = sr.readln()
        let rk = sr.seek(SeekPosition.Begin(0))
        let again = linesOf17(sr)
        @Expect(first == Some("aaa") && rk == 0, true)
        @Expect(again.size, 3)
        @Expect(again[0], "aaa")
        @Expect(again[2], "ccc")
    }

    @TestCase
    func redSrSeekCurrentAnchorInconsistentWithPosition(): Unit {
        let srA = StringReader(ByteBuffer("aaa\nbbb\nccc\n".toArray()))
        let _ = srA.readln()
        let _ = srA.readln()
        let viaSeekFirst = srA.seek(SeekPosition.Current(0))
        let posAfterSeek = srA.position

        let srB = StringReader(ByteBuffer("aaa\nbbb\nccc\n".toArray()))
        let _ = srB.readln()
        let _ = srB.readln()
        let posFresh = srB.position

        @Expect(viaSeekFirst, 8)
        @Expect(posAfterSeek, 8)
        @Expect(posFresh, 8)
        @Expect(viaSeekFirst == posFresh, true)
    }

    @TestCase
    func pinSeekCurrentAfterPositionCall(): Unit {
        let sr = StringReader(ByteBuffer("aaa\nbbb\nccc\n".toArray()))
        let _ = sr.readln()
        let _ = sr.readln()
        let _ = sr.position
        let rk = sr.seek(SeekPosition.Current(-4))
        let lines = linesOf17(sr)
        @Expect(rk, 4)
        @Expect(lines.size, 2)
        @Expect(lines[0], "bbb")
        @Expect(lines[1], "ccc")
    }

    @TestCase
    func pinSeekCurrentWithoutPositionCall(): Unit {
        let sr = StringReader(ByteBuffer("aaa\nbbb\nccc\n".toArray()))
        let _ = sr.readln()
        let _ = sr.readln()
        let rk = sr.seek(SeekPosition.Current(-4))
        let lines = linesOf17(sr)
        @Expect(rk, 8)
        @Expect(lines.size, 1)
        @Expect(lines[0], "ccc")
    }

    @TestCase
    func seekEndAnchor(): Unit {
        let sr = StringReader(ByteBuffer("aaa\nbbb\nccc\n".toArray()))
        let rk = sr.seek(SeekPosition.End(-8))
        let lines = linesOf17(sr)
        @Expect(rk, 4)
        @Expect(lines.size, 2)
        @Expect(lines[0], "bbb")
    }

    @TestCase
    func drainSeekRedrainInvariant(): Unit {
        let sr = StringReader(ByteBuffer("l1\nl2\nl3\n".toArray()))
        let d1 = linesOf17(sr)
        @Expect(sr.remainLength, 0)
        let _ = sr.seek(SeekPosition.Begin(0))
        let d2 = linesOf17(sr)
        @Expect(d1.size, 3)
        @Expect(d2.size, 3)
        @Expect(d2[2], "l3")
    }

    @TestCase
    func largeStream10kSeekBackRereadsAll(): Unit {
        var big = ArrayList<Byte>()
        for (ln in 0..500) {
            for (b in "${ln}".toArray()) {
                big.add(b)
            }
            big.add(UInt8(120 + (ln % 3)))
            big.add(10)
        }
        let sr = StringReader(ByteBuffer(big.toArray()))
        let l1 = sr.readln()
        let l2 = sr.readln()
        let _ = sr.seek(SeekPosition.Begin(0))
        let all = linesOf17(sr)
        @Expect(l1 == Some("0x") && l2 == Some("1y"), true)
        @Expect(all.size, 500)
        @Expect(all[0], "0x")
        @Expect(all[499], "499y")
    }

    @TestCase
    func seekMidRuneThrowsContentFormat(): Unit {
        let sr = StringReader(ByteBuffer("a你b\nx\n".toArray()))
        let _ = sr.seek(SeekPosition.Begin(2))
        let s = shape17 {
            let _ = sr.read()
        }
        @Expect(s.startsWith("THROW|Invalid UTF-8"), true)
    }

    @TestCase
    func readUntilAfterSeekBack(): Unit {
        let sr = StringReader(ByteBuffer("abc\ndef\n".toArray()))
        let _ = sr.readln()
        let _ = sr.seek(SeekPosition.Begin(0))
        let u1 = sr.readUntil(r'\n')
        let l = sr.readln()
        @Expect(u1 == Some("abc\n") && l == Some("def"), true)
    }
}
