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

var prngMcH: Int64 = 20261204

func rndMcH(): Int64 {
    prngMcH = ((prngMcH & 0xFFFF) * 1103 + 12345) & 0x7FFFFFFF
    prngMcH
}

func rndModMcH(m: Int64): Int64 {
    rndMcH() % m
}

func bytesEqMcH(a: Array<Byte>, b: Array<Byte>): Bool {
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

func randBytesMcH(n: Int64): Array<Byte> {
    let a = Array<Byte>(n, repeat: 0)
    for (i in 0..n) {
        a[i] = UInt8(65 + rndModMcH(26))
    }
    a
}

class ModelMultiH {
    var t: ArrayList<ArrayList<Byte>>
    init(n: Int64) {
        this.t = ArrayList<ArrayList<Byte>>()
        for (_ in 0..n) {
            t.add(ArrayList<Byte>())
        }
    }
    func write(b: Array<Byte>): Unit {
        for (i in 0..t.size) {
            for (x in b) {
                t[i].add(x)
            }
        }
    }
    func direct(i: Int64, b: Array<Byte>): Unit {
        for (x in b) {
            t[i].add(x)
        }
    }
    func content(i: Int64): Array<Byte> {
        t[i].toArray()
    }
}

class ModelChainedH {
    var streams: Array<Array<Byte>>
    public var si: Int64 = 0
    public var sp: Int64 = 0
    init(contents: Array<Array<Byte>>) {
        this.streams = contents
    }
    func read(k: Int64): Array<Byte> {
        var acc = ArrayList<Byte>()
        while (si < streams.size && sp >= streams[si].size) {
            si += 1
            sp = 0
        }
        if (si >= streams.size) {
            return acc.toArray()
        }
        let cur = streams[si]
        let take = minH(k, cur.size - sp)
        for (i in 0..take) {
            acc.add(cur[sp + i])
        }
        sp += take
        if (sp >= cur.size) {
            si += 1
            sp = 0
        }
        acc.toArray()
    }
    func remaining(): Int64 {
        var n: Int64 = 0
        for (i in si..streams.size) {
            if (i == si) {
                n += streams[i].size - sp
            } else {
                n += streams[i].size
            }
        }
        n
    }
}

func minH(a: Int64, b: Int64): Int64 {
    if (a < b) {
        a
    } else {
        b
    }
}

func drainMcH(s: InputStream): Array<Byte> {
    var acc = ArrayList<Byte>()
    while (true) {
        let b = Array<Byte>(32, repeat: 0)
        let k = s.read(b)
        if (k == 0) {
            break
        }
        for (i in 0..k) {
            acc.add(b[i])
        }
    }
    acc.toArray()
}

@Test
class TestMultiModelDiffH {
    @TestCase
    func multi300OpsMixedPaths(): Unit {
        var mism = 0
        let t1 = ByteBuffer()
        let t2 = ByteBuffer()
        let t3 = ByteBuffer()
        let multi = MultiOutputStream([t1, t2, t3])
        let m = ModelMultiH(3)
        for (op in 0..300) {
            let n = 1 + rndModMcH(24)
            let bytes = randBytesMcH(n)
            if (rndModMcH(4) == 0) {
                let which = rndModMcH(3)
                if (which == 0) {
                    t1.write(bytes)
                    m.direct(0, bytes)
                } else if (which == 1) {
                    t2.write(bytes)
                    m.direct(1, bytes)
                } else {
                    t3.write(bytes)
                    m.direct(2, bytes)
                }
            } else {
                multi.write(bytes)
                m.write(bytes)
            }
            if (!bytesEqMcH(t1.bytes(), m.content(0)) || !bytesEqMcH(t2.bytes(), m.content(1)) ||
                !bytesEqMcH(t3.bytes(), m.content(2))) {
                mism += 1
            }
        }
        multi.flush()
        @Expect(mism, 0)
    }

    @TestCase
    func nestedVsFlatConsistency(): Unit {
        let n1 = ByteBuffer()
        let n2 = ByteBuffer()
        let n3 = ByteBuffer()
        let nested = MultiOutputStream([MultiOutputStream([n1, n2]), n3])
        let f1 = ByteBuffer()
        let f2 = ByteBuffer()
        let f3 = ByteBuffer()
        let flat = MultiOutputStream([f1, f2, f3])
        var expect = ArrayList<Byte>()
        for (_ in 0..50) {
            let bytes = randBytesMcH(1 + rndModMcH(10))
            nested.write(bytes)
            flat.write(bytes)
            for (x in bytes) {
                expect.add(x)
            }
        }
        nested.flush()
        flat.flush()
        let fe = expect.toArray()
        @Expect(bytesEqMcH(n1.bytes(), fe) && bytesEqMcH(n2.bytes(), fe) &&
            bytesEqMcH(n3.bytes(), fe), true)
        @Expect(bytesEqMcH(f1.bytes(), fe) && bytesEqMcH(f2.bytes(), fe) &&
            bytesEqMcH(f3.bytes(), fe), true)
    }
}

@Test
class TestChainedModelDiffH {
    @TestCase
    func chained40RandomReads(): Unit {
        var mism = 0
        let contents = [
            "0123456789".toArray(),
            "ABCDEFGHIJ".toArray(),
            Array<Byte>(),
            "klmnopqrst".toArray()
        ]
        let chained = ChainedInputStream([
            ByteBuffer(contents[0]), ByteBuffer(contents[1]),
            ByteBuffer(contents[2]), ByteBuffer(contents[3])
        ])
        let m = ModelChainedH(contents)
        for (op in 0..40) {
            let k = 1 + rndModMcH(12)
            let buf = Array<Byte>(k, repeat: 0)
            let n = chained.read(buf)
            let want = m.read(k)
            if (n != want.size || !bytesEqMcH(buf.slice(0, n), want)) {
                mism += 1
            }
        }
        let rest = drainMcH(chained)
        let restM = m.read(m.remaining())
        if (!bytesEqMcH(rest, restM) || m.remaining() != 0) {
            mism += 1
        }
        @Expect(mism, 0)
    }

    @TestCase
    func chainedOverBuffered30Ops(): Unit {
        var mism = 0
        let contents = [
            "abcdefghij".toArray(),
            "klmnopqrst".toArray()
        ]
        let chained = ChainedInputStream([
            BufferedInputStream(ByteBuffer(contents[0]), 3),
            BufferedInputStream(ByteBuffer(contents[1]), 4)
        ])
        let m = ModelChainedH(contents)
        for (op in 0..30) {
            let k = 1 + rndModMcH(9)
            let buf = Array<Byte>(k, repeat: 0)
            let n = chained.read(buf)
            let want = m.read(k)
            if (n != want.size || !bytesEqMcH(buf.slice(0, n), want)) {
                mism += 1
            }
        }
        let rest = drainMcH(chained)
        let restM = m.read(m.remaining())
        if (!bytesEqMcH(rest, restM) || m.remaining() != 0) {
            mism += 1
        }
        @Expect(mism, 0)
    }
}
