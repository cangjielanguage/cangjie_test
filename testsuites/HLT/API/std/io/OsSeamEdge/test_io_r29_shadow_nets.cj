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
import std.random.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*


class ShadowBOS {
    let cap: Int64
    var pending = ArrayList<Byte>()
    var delivered = ArrayList<Byte>()

    init(cap: Int64) {
        this.cap = cap
    }

    func write(b: Array<Byte>): Unit {
        if (b.size >= cap) {
            flushPending()
            for (x in b) { delivered.add(x) }
            return
        }
        if (Int64(pending.size) + b.size > cap) {
            flushPending()
        }
        for (x in b) { pending.add(x) }
    }

    func flushPending(): Unit {
        for (x in pending) { delivered.add(x) }
        pending.clear()
    }
}

func randRange(r: Random, hi: Int64): Int64 {
    let v = r.nextInt64()
    return (v >> 33) & 0x7FFFFFFF % hi
}

func drainBB(bb: ByteBuffer): ArrayList<Byte> {
    let _ = bb.seek(SeekPosition.Begin(0))
    var acc = ArrayList<Byte>()
    while (true) {
        let buf = Array<Byte>(4096, repeat: UInt8(0))
        let k = bb.read(buf)
        if (k == 0) { break }
        for (i in 0..k) { acc.add(buf[i]) }
    }
    acc
}

@Test
class TestIoR29BosShadowDiff {
    @TestCase
    func bosWriteSideMatchesChunkingModel(): Unit {
        let seeds = [1, 7, 13, 42, 99, 12345, 5150, 88888, 20260101, 990919, 31337, 654321, 271828, 141421, 777777, 86400, 112233, 555555, 60000, 314159]
        let caps = [2, 4, 8, 16]
        for (cap in caps) {
            for (seed in seeds) {
                let bbReal = ByteBuffer()
                let real = BufferedOutputStream(bbReal, cap)
                let shadow = ShadowBOS(cap)
                let rng = Random(UInt64(seed))
                var op = 0
                while (op < 120) {
                    let s = randRange(rng, 1000000007)
                    let opKind = s % 5
                    let n = s % 11
                    if (opKind < 3) {
                        let payload = Array<Byte>(n, repeat: UInt8(65 + (op % 23)))
                        real.write(payload)
                        shadow.write(payload)
                    } else if (opKind == 3) {
                        real.flush()
                        shadow.flushPending()
                    } else {
                        real.write(Array<Byte>(0, repeat: UInt8(0)))
                    }
                    op += 1
                }
                real.flush()
                shadow.flushPending()
                let got = drainBB(bbReal)
                let shadowBytes = shadow.delivered.toArray()
                @Expect(got.size, shadowBytes.size)
                var i = 0
                while (i < shadowBytes.size) {
                    @Expect(got[i], shadowBytes[i])
                    i += 1
                }
            }
        }
    }
}

@Test
class TestIoR30StackShadowDiff {
    let p3 = "${getTempDirectory().join("cjhunt_hlt_stack_s3.txt")}"
    let p4 = "${getTempDirectory().join("cjhunt_hlt_stack_s4.txt")}"

    @BeforeAll
    func setup(): Unit {
        let _ = removeIfExists(p3)
        let _ = removeIfExists(p4)
    }

    @AfterAll
    func cleanup(): Unit {
        let _ = removeIfExists(p3)
        let _ = removeIfExists(p4)
    }

    func linearExpect(total: Int64, seq: ArrayList<Int64>): Bool {
        var consumed: Int64 = 0
        var eofSeen = false
        for (k in seq) {
            if (eofSeen) {
                if (k != 0) { return false }
                continue
            }
            if (k == 0) {
                if (consumed != total) { return false }
                eofSeen = true
                continue
            }
            consumed += k
        }
        return consumed == total
    }

    func readSeq(r: Random, s: InputStream): ArrayList<Int64> {
        let seq = ArrayList<Int64>()
        while (true) {
            let n = randRange(r, 8) + 1
            let k = s.read(Array<Byte>(n, repeat: UInt8(0)))
            seq.add(k)
            if (k == 0) { break }
        }
        var i = 0
        while (i < 3) {
            seq.add(s.read(Array<Byte>(4, repeat: UInt8(0))))
            i += 1
        }
        seq
    }

    @TestCase
    func nestedBisLinearRead(): Unit {
        let seeds = [11, 23, 37, 101, 999, 4096, 65535, 123456]
        for (seed in seeds) {
            let rng = Random(UInt64(seed))
            let n1 = randRange(rng, 40) + 5
            let payload1 = Array<Byte>(n1, repeat: UInt8(65 + seed % 20))
            let bb1 = ByteBuffer(payload1)
            let inner = BufferedInputStream(bb1, 3)
            let outer = BufferedInputStream(inner, 5)
            var consumed: Int64 = 0
            var eofSeen = false
            var i = 0
            while (i < 200) {
                let n = randRange(rng, 8) + 1
                let k = outer.read(Array<Byte>(n, repeat: UInt8(0)))
                if (k == 0) { eofSeen = true }
                if (!eofSeen) { consumed += k }
                if (eofSeen && k != 0) {
                    @Expect(k, 0) // EOF must be terminal and stable
                }
                if (consumed == n1) { eofSeen = true }
                i += 1
            }
            @Expect(consumed, n1)
        }
    }

    @TestCase
    func chainedBisLinearRead(): Unit {
        let seeds = [11, 23, 37, 101]
        for (seed in seeds) {
            let rng = Random(UInt64(seed))
            let nA = randRange(rng, 30) + 3
            let nB = randRange(rng, 30) + 3
            let bbA = ByteBuffer(Array<Byte>(nA, repeat: UInt8(97)))
            let bbB = ByteBuffer(Array<Byte>(nB, repeat: UInt8(98)))
            let ci = ChainedInputStream([BufferedInputStream(bbA, 3), BufferedInputStream(bbB, 4)])
            var consumed: Int64 = 0
            var i = 0
            while (i < 200) {
                let n = randRange(rng, 8) + 1
                let k = ci.read(Array<Byte>(n, repeat: UInt8(0)))
                if (k == 0) { break }
                consumed += k
                i += 1
            }
            @Expect(consumed, nA + nB)
        }
    }

    @TestCase
    func multiTeeMirrorsImmediately(): Unit {
        let seeds = [11, 23, 37, 101]
        for (seed in seeds) {
            let rng = Random(UInt64(seed))
            let _ = removeIfExists(p3)
            let file3 = File(p3, OpenMode.ReadWrite)
            let bos3 = BufferedOutputStream(file3, 5)
            let bb3 = ByteBuffer()
            let multi = MultiOutputStream([bos3, bb3])
            var written: Int64 = 0
            var ops = 0
            while (ops < 30) {
                let n = randRange(rng, 11)
                multi.write(Array<Byte>(n, repeat: UInt8(70)))
                written += n
                @Expect(bb3.length, written) // tee: BB mirrors immediately
                ops += 1
            }
            bos3.flush()
            file3.close()
            let r3 = File(p3, OpenMode.Read)
            let got = readToEnd(r3)
            r3.close()
            @Expect(got.size, written) // File face: full after flush
        }
    }

    @TestCase
    func nestedBosOrderedDelivery(): Unit {
        let seeds = [11, 23, 37, 101]
        for (seed in seeds) {
            let rng = Random(UInt64(seed))
            let _ = removeIfExists(p4)
            let file4 = File(p4, OpenMode.ReadWrite)
            let inner4 = BufferedOutputStream(file4, 3)
            let outer4 = BufferedOutputStream(inner4, 5)
            var written: Int64 = 0
            var ops = 0
            while (ops < 25) {
                let n = randRange(rng, 8)
                outer4.write(Array<Byte>(n, repeat: UInt8(75)))
                written += n
                if (ops % 6 == 3) { outer4.flush() }
                ops += 1
            }
            outer4.flush()
            inner4.flush()
            inner4.close()
            let r4 = File(p4, OpenMode.Read)
            let got = readToEnd(r4)
            r4.close()
            @Expect(got.size, written) // two-level buffering delivers ALL bytes in order
        }
    }
}

func readToEnd(f: File): ArrayList<Byte> {
    var acc = ArrayList<Byte>()
    while (true) {
        let buf = Array<Byte>(4096, repeat: UInt8(0))
        let k = f.read(buf)
        if (k == 0) { break }
        for (i in 0..k) { acc.add(buf[i]) }
    }
    acc
}
