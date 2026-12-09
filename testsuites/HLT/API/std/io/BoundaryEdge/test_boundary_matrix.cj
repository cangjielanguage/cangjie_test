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

class DribbleReaderB <: InputStream {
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

func bytesEqBm(a: Array<Byte>, b: Array<Byte>): Bool {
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

func lcgBytesBm(n: Int64, seed: Int64): Array<Byte> {
    let a = Array<Byte>(n, repeat: 0)
    var s = seed
    for (i in 0..n) {
        s = (s * 1103515245 + 12345) & 0x7FFFFFFF
        a[i] = UInt8(s & 0xFF)
    }
    a
}

func strOfBm(b: Array<Byte>): String {
    String.fromUtf8(b)
}

func drainBisBm(cap: Int64, src: ByteBuffer): Array<Byte> {
    let bis = BufferedInputStream(src, cap)
    var acc = ArrayList<Byte>()
    while (true) {
        let b = Array<Byte>(4096, repeat: 0)
        let k = bis.read(b)
        if (k == 0) {
            break
        }
        for (i in 0..k) {
            acc.add(b[i])
        }
    }
    acc.toArray()
}

func drainBosBm(cap: Int64, data: Array<Byte>): Array<Byte> {
    let sink = ByteBuffer()
    let bos = BufferedOutputStream(sink, cap)
    bos.write(data)
    bos.flush()
    sink.bytes()
}

@Test
class TestBoundarySizeMatrix {
    @TestCase
    func sizes0And1(): Unit {
        var ok = true
        for (sz in [0, 1]) {
            let data = lcgBytesBm(sz, 100 + sz)
            for (cap in [3, 16, 4096]) {
                if (!bytesEqBm(drainBisBm(cap, ByteBuffer(data)), data)) {
                    ok = false
                }
                if (!bytesEqBm(drainBosBm(cap, data), data)) {
                    ok = false
                }
            }
        }
        @Expect(ok, true)
    }

    @TestCase
    func sizesAround32(): Unit {
        var ok = true
        for (sz in [31, 32, 33]) {
            let data = lcgBytesBm(sz, 100 + sz)
            for (cap in [3, 16, 4096]) {
                if (!bytesEqBm(drainBisBm(cap, ByteBuffer(data)), data)) {
                    ok = false
                }
                if (!bytesEqBm(drainBosBm(cap, data), data)) {
                    ok = false
                }
            }
        }
        @Expect(ok, true)
    }

    @TestCase
    func sizesAround4096(): Unit {
        var ok = true
        for (sz in [4095, 4096, 4097]) {
            let data = lcgBytesBm(sz, 100 + sz)
            for (cap in [3, 16, 4096]) {
                if (!bytesEqBm(drainBisBm(cap, ByteBuffer(data)), data)) {
                    ok = false
                }
                if (!bytesEqBm(drainBosBm(cap, data), data)) {
                    ok = false
                }
            }
        }
        @Expect(ok, true)
    }
}

@Test
class TestUtf8StraddleMatrix {
    @TestCase
    func twoByteCharStraddles4096(): Unit {
        let w: Array<Byte> = [0xC3, 0xA9]
        var ok = true
        for (start in 4093..=4097) {
            var payload = ArrayList<Byte>()
            for (i in 0..start) {
                payload.add(97)
            }
            for (x in w) {
                payload.add(x)
            }
            for (i in start + w.size..4098) {
                payload.add(98)
            }
            payload.add(10)
            let arr = payload.toArray()
            let got = StringReader(ByteBuffer(arr)).readToEnd()
            if (got != strOfBm(arr)) {
                ok = false
            }
            let sr2 = StringReader(DribbleReaderB(arr, 1))
            var got2 = ""
            while (true) {
                let c = sr2.read()
                if (c == None) {
                    break
                }
                got2 += c.getOrThrow().toString()
            }
            if (got2 != strOfBm(arr)) {
                ok = false
            }
        }
        @Expect(ok, true)
    }

    @TestCase
    func threeByteCharStraddles4096(): Unit {
        let w: Array<Byte> = [0xE4, 0xBD, 0xA0]
        var ok = true
        for (start in 4093..=4097) {
            var payload = ArrayList<Byte>()
            for (i in 0..start) {
                payload.add(97)
            }
            for (x in w) {
                payload.add(x)
            }
            for (i in start + w.size..4098) {
                payload.add(98)
            }
            payload.add(10)
            let arr = payload.toArray()
            let got = StringReader(ByteBuffer(arr)).readToEnd()
            if (got != strOfBm(arr)) {
                ok = false
            }
            let sr2 = StringReader(DribbleReaderB(arr, 1))
            var got2 = ""
            while (true) {
                let c = sr2.read()
                if (c == None) {
                    break
                }
                got2 += c.getOrThrow().toString()
            }
            if (got2 != strOfBm(arr)) {
                ok = false
            }
        }
        @Expect(ok, true)
    }

    @TestCase
    func fourByteCharStraddles4096(): Unit {
        let w: Array<Byte> = [0xF0, 0x9F, 0x98, 0x80]
        var ok = true
        for (start in 4093..=4097) {
            var payload = ArrayList<Byte>()
            for (i in 0..start) {
                payload.add(97)
            }
            for (x in w) {
                payload.add(x)
            }
            for (i in start + w.size..4098) {
                payload.add(98)
            }
            payload.add(10)
            let arr = payload.toArray()
            let got = StringReader(ByteBuffer(arr)).readToEnd()
            if (got != strOfBm(arr)) {
                ok = false
            }
            let sr2 = StringReader(DribbleReaderB(arr, 1))
            var got2 = ""
            while (true) {
                let c = sr2.read()
                if (c == None) {
                    break
                }
                got2 += c.getOrThrow().toString()
            }
            if (got2 != strOfBm(arr)) {
                ok = false
            }
        }
        @Expect(ok, true)
    }
}
