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

class ZmSrcZf16 <: InputStream {
    let data: Array<Byte>
    var pos: Int64 = 0
    let injectAtPos: Int64
    var injected: Bool = false
    init(data: Array<Byte>, injectAtPos: Int64) {
        this.data = data
        this.injectAtPos = injectAtPos
    }
    public func read(buffer: Array<Byte>): Int64 {
        if (pos >= data.size) {
            return 0
        }
        if (!injected && pos >= injectAtPos) {
            injected = true
            return 0
        }
        var take = data.size - pos
        if (take > 2) {
            take = 2
        }
        for (i in 0..take) {
            buffer[i] = data[pos + i]
        }
        pos += take
        return take
    }
}

func drainLinesZf16<T>(sr: StringReader<T>): ArrayList<String> where T <: InputStream {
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

func tokensStrZf16(a: ArrayList<String>): String {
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

@Test
class TestStringReaderZeroMidlineTokenCommit {
    @TestCase
    func redInj2NoTokenSplitWithoutCr(): Unit {
        let t = drainLinesZf16(StringReader(ZmSrcZf16("abc\r\nx\r\n".toArray(), 2)))
        @Expect(tokensStrZf16(t), "[\"abc\",\"x\"]")
    }

    @TestCase
    func redInj4NoPhantomEmptyLine(): Unit {
        let t = drainLinesZf16(StringReader(ZmSrcZf16("abc\r\nx\r\n".toArray(), 4)))
        @Expect(tokensStrZf16(t), "[\"abc\",\"x\"]")
    }

    @TestCase
    func redInj6NoTrailingPhantomEmptyLine(): Unit {
        let t = drainLinesZf16(StringReader(ZmSrcZf16("abc\r\nx\r\n".toArray(), 6)))
        @Expect(tokensStrZf16(t), "[\"abc\",\"x\"]")
    }

    @TestCase
    func redLinesIteratorNoTokenSplit(): Unit {
        let sr = StringReader(ZmSrcZf16("abc\r\nx\r\n".toArray(), 4))
        var acc = ArrayList<String>()
        for (line in sr.lines()) {
            acc.add(line)
        }
        @Expect(tokensStrZf16(acc), "[\"abc\",\"x\"]")
    }

    @TestCase
    func redReadUntilCompleteTokens(): Unit {
        let sr = StringReader(ZmSrcZf16("abc\r\nx\r\n".toArray(), 4))
        let u1 = sr.readUntil(r'\n')
        let u2 = sr.readUntil(r'\n')
        @Expect(u1.getOrThrow(), "abc\r\n")
        @Expect(u2.getOrThrow(), "x\r\n")
    }

    @TestCase
    func greenNoZeroQuotaControl(): Unit {
        let t = drainLinesZf16(StringReader(ZmSrcZf16("abc\r\nx\r\n".toArray(), 9999)))
        @Expect(tokensStrZf16(t), "[\"abc\",\"x\"]")
    }

    @TestCase
    func greenBisWrappedControl(): Unit {
        let t = drainLinesZf16(StringReader(BufferedInputStream(ZmSrcZf16("abc\r\nx\r\n".toArray(), 9999), 4096)))
        @Expect(tokensStrZf16(t), "[\"abc\",\"x\"]")
    }

    @TestCase
    func greenReadToEndRetriesOnZero(): Unit {
        let sr = StringReader(ZmSrcZf16("abc\r\nx\r\n".toArray(), 4))
        @Expect(sr.readToEnd(), "abc\r\nx\r\n")
    }

    @TestCase
    func atStartZeroIsPermanentEof(): Unit {
        let t = drainLinesZf16(StringReader(ZmSrcZf16("abc\r\nx\r\n".toArray(), 0)))
        @Expect(t.size, 0)
    }
}
