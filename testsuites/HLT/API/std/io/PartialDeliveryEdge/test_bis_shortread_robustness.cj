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


class QuotaSrc17 <: InputStream & Seekable {
    let data: Array<Byte>
    var pos: Int64 = 0
    let quota: Int64
    init(data: Array<Byte>, quota: Int64) {
        this.data = data
        this.quota = quota
    }
    public func read(buffer: Array<Byte>): Int64 {
        var take = data.size - pos
        if (take > quota) {
            take = quota
        }
        if (take > buffer.size) {
            take = buffer.size
        }
        for (i in 0..take) {
            buffer[i] = data[pos + i]
        }
        pos += take
        return take
    }
    public func seek(sp: SeekPosition): Int64 {
        match (sp) {
            case Begin(d) =>
                pos = d
                d
            case Current(d) =>
                pos += d
                pos
            case End(d) =>
                pos = data.size + d
                pos
        }
    }
    public prop position: Int64 {
        get() { pos }
    }
    public prop remainLength: Int64 {
        get() {
            let r = data.size - pos
            if (r < 0) { 0 } else { r }
        }
    }
    public prop length: Int64 {
        get() { data.size }
    }
}

func drainBis17(bis: BufferedInputStream<QuotaSrc17>): String {
    var acc = ArrayList<Byte>()
    while (true) {
        let buf = Array<Byte>(64, repeat: 0)
        let k = bis.read(buf)
        if (k == 0) {
            break
        }
        for (i in 0..k) {
            acc.add(buf[i])
        }
    }
    String.fromUtf8(acc.toArray())
}

@Test
class TestBisShortReadRobustness {
    let PAYLOAD = "abcdefghij"

    @TestCase
    func byteWiseReadReassembles(): Unit {
        let bis = BufferedInputStream(QuotaSrc17(PAYLOAD.toArray(), 1), 3)
        var acc = ArrayList<Byte>()
        while (true) {
            let one = Array<Byte>(1, repeat: 0)
            let k = bis.read(one)
            if (k == 0) {
                break
            }
            acc.add(one[0])
        }
        @Expect(String.fromUtf8(acc.toArray()), PAYLOAD)
    }

    @TestCase
    func chunkedReadReassemblesAllQuotas(): Unit {
        for (q in [1, 2, 3]) {
            let bis = BufferedInputStream(QuotaSrc17(PAYLOAD.toArray(), q), 4)
            var acc = ArrayList<Byte>()
            while (true) {
                let buf = Array<Byte>(5, repeat: 0)
                let k = bis.read(buf)
                if (k == 0) {
                    break
                }
                for (i in 0..k) {
                    acc.add(buf[i])
                }
            }
            @Expect(String.fromUtf8(acc.toArray()), PAYLOAD)
        }
    }

    @TestCase
    func readToEndAllQuotas(): Unit {
        for (q in [1, 2, 3]) {
            let bis = BufferedInputStream(QuotaSrc17(PAYLOAD.toArray(), q), 2)
            @Expect(readToEnd(bis), PAYLOAD.toArray())
        }
    }

    @TestCase
    func readlnShortReadMixedNewlines(): Unit {
        let lines = "l1\nl2\r\nl3\r".toArray()
        let sr = StringReader(QuotaSrc17(lines, 1))
        let a = sr.readln()
        let b = sr.readln()
        let c = sr.readln()
        let d = sr.readln()
        @Expect(a == Some("l1") && b == Some("l2") && c == Some("l3") && d == None, true)
    }

    @TestCase
    func seekRescanRereadsFully(): Unit {
        let bis = BufferedInputStream(QuotaSrc17(PAYLOAD.toArray(), 2), 3)
        let _ = bis.read(Array<Byte>(5, repeat: 0))
        let _ = bis.seek(SeekPosition.Begin(0))
        @Expect(drainBis17(bis), PAYLOAD)
    }

    @TestCase
    func multibyteRuneAcrossQuotaBoundary(): Unit {
        let sr = StringReader(QuotaSrc17("a浣燽馃榾x".toArray(), 2))
        var acc = ""
        while (true) {
            let c = sr.read()
            if (let Some(v) <- c) {
                acc += v.toString()
            } else {
                break
            }
        }
        @Expect(acc, "a浣燽馃榾x")
    }
}
