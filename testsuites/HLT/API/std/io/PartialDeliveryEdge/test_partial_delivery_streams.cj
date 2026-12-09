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

func strOfB(b: Array<Byte>): String {
    String.fromUtf8(b)
}

class DribbleReader <: InputStream {
    let data: Array<Byte>
    public var pos: Int64 = 0
    let quota: Int64
    init(data: Array<Byte>, quota: Int64) {
        this.data = data
        this.quota = quota
    }
    public func read(buffer: Array<Byte>): Int64 {
        if (pos >= data.size) {
            return 0
        }
        var take = quota
        if (data.size - pos < take) {
            take = data.size - pos
        }
        if (buffer.size < take) {
            take = buffer.size
        }
        for (i in 0..take) {
            buffer[i] = data[pos + i]
        }
        pos += take
        take
    }
}

class ZeroThenData <: InputStream {
    let data: Array<Byte>
    public var calls: Int64 = 0
    public var pos: Int64 = 0
    init(data: Array<Byte>) {
        this.data = data
    }
    public func read(buffer: Array<Byte>): Int64 {
        calls += 1
        if (calls == 1) {
            return 0
        }
        if (pos >= data.size) {
            return 0
        }
        var take = data.size - pos
        if (buffer.size < take) {
            take = buffer.size
        }
        for (i in 0..take) {
            buffer[i] = data[pos + i]
        }
        pos += take
        take
    }
}

func drainAll<T>(s: BufferedInputStream<T>): String where T <: InputStream {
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
    strOfB(acc.toArray())
}

@Test
class TestDribbleReassembly {
    @TestCase
    func bisDrainsDribbledSourceExactly(): Unit {
        let bis = BufferedInputStream(DribbleReader("Hello World".toArray(), 1), 4)
        @Expect(drainAll(bis), "Hello World")
    }

    @TestCase
    func bisReadByteExactThroughDribble(): Unit {
        let bis = BufferedInputStream(DribbleReader("Hello World".toArray(), 2), 3)
        var seq = ""
        while (true) {
            let b = bis.readByte()
            if (b == None) {
                break
            }
            seq += String.fromUtf8([b.getOrThrow()])
        }
        @Expect(seq, "Hello World")
    }

    @TestCase
    func copyReassemblesDribbledSource(): Unit {
        let dst = ByteBuffer()
        let n = copy(DribbleReader("Hello World".toArray(), 1), to: dst)
        @Expect(n, 11)
        @Expect(strOfB(readToEnd(dst)), "Hello World")
    }

    @TestCase
    func chainOfDribblesConcatenatesExactly(): Unit {
        let ch = ChainedInputStream([
            DribbleReader("ab".toArray(), 1), DribbleReader("cd".toArray(), 1)
        ])
        var acc = ArrayList<Byte>()
        while (true) {
            let b = Array<Byte>(8, repeat: 0)
            let k = ch.read(b)
            if (k == 0) {
                break
            }
            for (i in 0..k) {
                acc.add(b[i])
            }
        }
        @Expect(strOfB(acc.toArray()), "abcd")
    }

    @TestCase
    func stringReaderReassemblesSplitCjkRune(): Unit {
        let sr = StringReader(DribbleReader("你好".toArray(), 1))
        var runes = ""
        while (true) {
            let c = sr.read()
            if (c == None) {
                break
            }
            runes += c.getOrThrow().toString()
        }
        @Expect(runes, "你好")
    }

    @TestCase
    func stringReaderCrlfSplitAcrossDribbles(): Unit {
        let mixed: Array<Byte> = [0x61u8, 0x0Du8, 0x0Au8, 0x62u8, 0x0Au8, 0x63u8]
        let sr = StringReader(DribbleReader(mixed, 1))
        let l1 = sr.readln()
        let l2 = sr.readln()
        let l3 = sr.readln()
        var ok = true
        if (let Some(v) <- l1) {
            ok = ok && v == "a"
        } else {
            ok = false
        }
        if (let Some(v) <- l2) {
            ok = ok && v == "b"
        } else {
            ok = false
        }
        if (let Some(v) <- l3) {
            ok = ok && v == "c"
        } else {
            ok = false
        }
        @Expect(ok, true)
    }
}

@Test
class TestMidStreamZeroSemantics {
    @TestCase
    func redMidStreamZeroShouldNotLoseDataBis(): Unit {
        let bis = BufferedInputStream(ZeroThenData("Hello World".toArray()), 4)
        @Expect(drainAll(bis), "Hello World")
    }

    @TestCase
    func redMidStreamZeroShouldNotLoseDataCopy(): Unit {
        let dst = ByteBuffer()
        let n = copy(ZeroThenData("Hello World".toArray()), to: dst)
        @Expect(n, 11)
        @Expect(strOfB(readToEnd(dst)), "Hello World")
    }
}
