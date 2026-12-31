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
import std.fs.*
import std.env.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

func drainLinesGp16<T>(sr: StringReader<T>): ArrayList<String> where T <: InputStream {
    let acc = ArrayList<String>()
    while (true) {
        let l = sr.readln()
        if (let Some(v) <- l) {
            acc.add(v)
        } else {
            break
        }
    }
    acc
}

func tokensStrGp16(a: ArrayList<String>): String {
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

func srTokensGp16(data: Array<Byte>): ArrayList<String> {
    drainLinesGp16(StringReader(ByteBuffer(data)))
}

func bisSrTokensGp16(data: Array<Byte>, cap: Int64): ArrayList<String> {
    drainLinesGp16(StringReader(BufferedInputStream(ByteBuffer(data), cap)))
}

@Test
class TestStringReaderGoScannerParity {
    @TestCase
    func trailingLfYieldsNoExtraToken(): Unit {
        @Expect(tokensStrGp16(srTokensGp16("a\n".toArray())), "[\"a\"]")
    }

    @TestCase
    func midEmptyTokenProduced(): Unit {
        @Expect(tokensStrGp16(srTokensGp16("a\n\n".toArray())), "[\"a\",\"\"]")
    }

    @TestCase
    func lfOnlyYieldsEmptyToken(): Unit {
        @Expect(tokensStrGp16(srTokensGp16("\n".toArray())), "[\"\"]")
    }

    @TestCase
    func emptyStreamYieldsNoTokens(): Unit {
        @Expect(srTokensGp16("".toArray()).size, 0)
    }

    @TestCase
    func noTerminatorFinalToken(): Unit {
        @Expect(tokensStrGp16(srTokensGp16("a".toArray())), "[\"a\"]")
    }

    @TestCase
    func finalLineWithoutLf(): Unit {
        @Expect(tokensStrGp16(srTokensGp16("a\nb".toArray())), "[\"a\",\"b\"]")
    }

    @TestCase
    func trailingEmptyLineBeforeEof(): Unit {
        @Expect(tokensStrGp16(srTokensGp16("a\nb\n\n".toArray())), "[\"a\",\"b\",\"\"]")
    }

    @TestCase
    func threeEmptyLines(): Unit {
        @Expect(tokensStrGp16(srTokensGp16("\n\n\n".toArray())), "[\"\",\"\",\"\"]")
    }

    @TestCase
    func crlfStrippedInLine(): Unit {
        @Expect(tokensStrGp16(srTokensGp16("a\r\n".toArray())), "[\"a\"]")
    }

    @TestCase
    func eofBareCrIsSeparator(): Unit {
        @Expect(tokensStrGp16(srTokensGp16("a\r".toArray())), "[\"a\"]")
    }

    @TestCase
    func crOnlyYieldsEmptyToken(): Unit {
        @Expect(tokensStrGp16(srTokensGp16("\r".toArray())), "[\"\"]")
    }

    @TestCase
    func crlfAcrossBisCap1Boundary(): Unit {
        @Expect(tokensStrGp16(bisSrTokensGp16("abc\r\nx\r\n".toArray(), 1)), "[\"abc\",\"x\"]")
    }

    @TestCase
    func crlfAcrossBisCap4Boundary(): Unit {
        @Expect(tokensStrGp16(bisSrTokensGp16("abc\r\nx\r\n".toArray(), 4)), "[\"abc\",\"x\"]")
    }

    @TestCase
    func multibyteAcrossBisSmallCaps(): Unit {
        @Expect(tokensStrGp16(bisSrTokensGp16("é\r\nb\r\n".toArray(), 1)), "[\"é\",\"b\"]")
        @Expect(tokensStrGp16(bisSrTokensGp16("é\r\nb\r\n".toArray(), 2)), "[\"é\",\"b\"]")
        @Expect(tokensStrGp16(bisSrTokensGp16("é\r\nb\r\n".toArray(), 3)), "[\"é\",\"b\"]")
    }

    @TestCase
    func fileFaceTokenMatrix(): Unit {
        let p = "${getTempDirectory().join("cjhunt_hlt_gs_lines.txt")}"
        let fw = File(p, OpenMode.Write)
        fw.write("a\n\nb\r\n".toArray())
        fw.close()
        let fr = File(p, OpenMode.Read)
        @Expect(tokensStrGp16(drainLinesGp16(StringReader(fr))), "[\"a\",\"\",\"b\"]")
        fr.close()
        let _ = removeIfExists(p)
    }

    @TestCase
    func fileSeekNewWrapperRereads(): Unit {
        let p = "${getTempDirectory().join("cjhunt_hlt_gs_reread.txt")}"
        let fw = File(p, OpenMode.Write)
        fw.write("a\n\nb\r\n".toArray())
        fw.close()
        let fr = File(p, OpenMode.Read)
        let _ = drainLinesGp16(StringReader(fr))
        let _ = fr.seek(SeekPosition.Begin(0))
        @Expect(tokensStrGp16(drainLinesGp16(StringReader(fr))), "[\"a\",\"\",\"b\"]")
        fr.close()
        let _ = removeIfExists(p)
    }

    @TestCase
    func linesParityTrailingEmpty(): Unit {
        let sr = StringReader(ByteBuffer("a\nb\n\n".toArray()))
        var acc = ArrayList<String>()
        for (line in sr.lines()) {
            acc.add(line)
        }
        @Expect(tokensStrGp16(acc), "[\"a\",\"b\",\"\"]")
    }

    @TestCase
    func linesParityEmptyCorpus(): Unit {
        let sr = StringReader(ByteBuffer("\n\n\n".toArray()))
        var acc = ArrayList<String>()
        for (line in sr.lines()) {
            acc.add(line)
        }
        @Expect(tokensStrGp16(acc), "[\"\",\"\",\"\"]")
    }
}
