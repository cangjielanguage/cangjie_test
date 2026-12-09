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

func strOfW2(b: Array<Byte>): String {
    String.fromUtf8(b)
}

func roundTripW(fn: (StringWriter<ByteBuffer>) -> Unit): String {
    let sink = ByteBuffer()
    let sw = StringWriter(sink)
    fn(sw)
    sw.flush()
    strOfW2(readToEnd(sink))
}

@Test
class TestStringWriterWriteSideSplit {
    @TestCase
    func threeByteRuneStraddles4096(): Unit {
        let got = roundTripW { w =>
            w.write(strOfW2(Array<Byte>(4095, repeat: 97)))
            w.write(r'你')
            w.write(strOfW2(Array<Byte>(100, repeat: 98)))
        }
        @Expect(got, "${strOfW2(Array<Byte>(4095, repeat: 97))}你${strOfW2(Array<Byte>(100, repeat: 98))}")
    }

    @TestCase
    func fourByteRuneStraddles4096(): Unit {
        let got = roundTripW { w =>
            w.write(strOfW2(Array<Byte>(4094, repeat: 97)))
            w.write(r'😀')
            w.write(strOfW2(Array<Byte>(100, repeat: 98)))
        }
        @Expect(got, "${strOfW2(Array<Byte>(4094, repeat: 97))}😀${strOfW2(Array<Byte>(100, repeat: 98))}")
    }

    @TestCase
    func twoByteRuneStraddles4096(): Unit {
        let got = roundTripW { w =>
            w.write(strOfW2(Array<Byte>(4095, repeat: 97)))
            w.write(r'é')
            w.write(strOfW2(Array<Byte>(100, repeat: 98)))
        }
        @Expect(got, "${strOfW2(Array<Byte>(4095, repeat: 97))}é${strOfW2(Array<Byte>(100, repeat: 98))}")
    }

    @TestCase
    func runeByRuneAcrossBoundary(): Unit {
        let got = roundTripW { w =>
            w.write(strOfW2(Array<Byte>(4095, repeat: 97)))
            w.write(r'你')
            w.write(r'好')
            w.write(strOfW2(Array<Byte>(100, repeat: 98)))
        }
        @Expect(got, "${strOfW2(Array<Byte>(4095, repeat: 97))}你好${strOfW2(Array<Byte>(100, repeat: 98))}")
    }

    @TestCase
    func intermediateStateExactAfterFlush(): Unit {
        let sink = ByteBuffer()
        let sw = StringWriter(sink)
        sw.write(strOfW2(Array<Byte>(4095, repeat: 97)))
        sw.write(r'你')
        sw.flush()
        @Expect(sink.bytes().size, 4098)
        @Expect(strOfW2(readToEnd(sink)), "${strOfW2(Array<Byte>(4095, repeat: 97))}你")
    }

    @TestCase
    func throughBufferedOddCapExact(): Unit {
        let sink = ByteBuffer()
        let bos = BufferedOutputStream(sink, 7)
        let sw = StringWriter(bos)
        sw.write(strOfW2(Array<Byte>(4095, repeat: 97)))
        sw.write(r'你')
        sw.write(r'好')
        sw.write(strOfW2(Array<Byte>(100, repeat: 98)))
        sw.flush()
        bos.flush()
        let got = strOfW2(readToEnd(sink))
        @Expect(got, "${strOfW2(Array<Byte>(4095, repeat: 97))}你好${strOfW2(Array<Byte>(100, repeat: 98))}")
    }

    @TestCase
    func denseCjkAcrossBuffers(): Unit {
        let sink = ByteBuffer()
        let sw = StringWriter(sink)
        var expect = ""
        for (_ in 0..3000) {
            sw.write(r'中')
            expect += "中"
        }
        sw.flush()
        @Expect(strOfW2(readToEnd(sink)), expect)
    }

    @TestCase
    func writelnAtBoundary(): Unit {
        let got = roundTripW { w =>
            w.write(strOfW2(Array<Byte>(4095, repeat: 97)))
            w.writeln(r'你')
            w.write("tail")
        }
        @Expect(got, "${strOfW2(Array<Byte>(4095, repeat: 97))}你\ntail")
    }

    @TestCase
    func mixedWidthRunesAroundBoundary(): Unit {
        let got = roundTripW { w =>
            w.write(strOfW2(Array<Byte>(4090, repeat: 97)))
            w.write("a中😀éb好😀cé")
        }
        @Expect(got, "${strOfW2(Array<Byte>(4090, repeat: 97))}a中😀éb好😀cé")
    }
}
