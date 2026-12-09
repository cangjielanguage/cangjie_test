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

var prngFz: Int64 = 20261203

func rndFz(): Int64 {
    prngFz = ((prngFz & 0xFFFF) * 1103 + 12345) & 0x7FFFFFFF
    prngFz
}

func rndModFz(m: Int64): Int64 {
    rndFz() % m
}

func bytesEqFz2(a: Array<Byte>, b: Array<Byte>): Bool {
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

func drainBisFz(bb: ByteBuffer, cap: Int64): Array<Byte> {
    bb.seek(SeekPosition.Begin(0))
    let bis = BufferedInputStream(bb, cap)
    var acc = ArrayList<Byte>()
    while (true) {
        let b = Array<Byte>(64, repeat: 0)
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

func drainReadByteFz(bb: ByteBuffer): Array<Byte> {
    bb.seek(SeekPosition.Begin(0))
    var acc = ArrayList<Byte>()
    while (true) {
        let b = bb.readByte()
        if (b == None) {
            break
        }
        acc.add(b.getOrThrow())
    }
    acc.toArray()
}

func drainDirectFz(bb: ByteBuffer): Array<Byte> {
    bb.seek(SeekPosition.Begin(0))
    readToEnd(bb)
}

func typeOfFz(e: Exception): String {
    let s = e.toString()
    var i = 0
    while (i < s.size && s[i] != 58) {
        i += 1
    }
    if (i < s.size) {
        return String.fromUtf8(s.toArray().slice(0, i))
    }
    s
}

func mTruncFz(b: Array<Byte>): Array<Byte> {
    if (b.size < 2) {
        return b
    }
    let keep = 1 + rndModFz(b.size - 1)
    b.slice(0, keep)
}

func mFlipFz(b: Array<Byte>): Array<Byte> {
    let out = Array<Byte>(b.size, repeat: 0)
    for (i in 0..b.size) {
        out[i] = b[i]
    }
    if (b.size > 0) {
        let k = rndModFz(b.size)
        out[k] = out[k] ^ UInt8(1 << rndModFz(8))
    }
    out
}

func mDupFz(b: Array<Byte>): Array<Byte> {
    if (b.size < 2 || b.size > 4096) {
        return b
    }
    let keep = b.size / 2
    var acc = ArrayList<Byte>()
    for (i in 0..b.size) {
        acc.add(b[i])
    }
    for (i in 0..keep) {
        acc.add(b[i])
    }
    acc.toArray()
}

func mGarbFz(b: Array<Byte>): Array<Byte> {
    var acc = ArrayList<Byte>()
    let at = rndModFz(b.size + 1)
    for (i in 0..at) {
        acc.add(b[i])
    }
    let n = 1 + rndModFz(4)
    for (_ in 0..n) {
        acc.add(UInt8(rndModFz(256)))
    }
    for (i in at..b.size) {
        acc.add(b[i])
    }
    acc.toArray()
}

func seedsFz(): ArrayList<Array<Byte>> {
    let ss = ArrayList<Array<Byte>>()
    ss.add("Hello World".toArray())
    var cjk = ArrayList<Byte>()
    for (_ in 0..40) {
        for (x in [0xE4u8, 0xBDu8, 0xA0u8]) {
            cjk.add(x)
        }
    }
    ss.add(cjk.toArray())
    ss.add("line1\r\nline2\nline3\r".toArray())
    ss.add([0x00u8, 0x7Fu8, 0xC2u8, 0x80u8, 0xE0u8, 0xA0u8, 0x80u8, 0xF0u8, 0x90u8, 0x80u8, 0x80u8])
    ss.add([0xC3u8, 0x28u8, 0x41u8, 0x80u8, 0xE0u8, 0x28u8, 0xF0u8, 0x28u8])
    ss.add(Array<Byte>(4097, repeat: 65))
    ss.add(Array<Byte>())
    ss.add([0x41u8])
    ss
}

func fuzzAllFz(): Int64 {
    var anomalies = 0
    let mutators = [mTruncFz, mFlipFz, mDupFz, mGarbFz]
    for (s in seedsFz()) {
        var cur = s
        for (m in mutators) {
            cur = m(s)
            var ref: Array<Byte> = Array<Byte>()
            var refType = ""
            try {
                ref = drainDirectFz(ByteBuffer(cur))
            } catch (e: Exception) {
                refType = typeOfFz(e)
            }
            var got3: Array<Byte> = Array<Byte>()
            var t3 = ""
            try {
                got3 = drainBisFz(ByteBuffer(cur), 3)
            } catch (e: Exception) {
                t3 = typeOfFz(e)
            }
            var gotRB: Array<Byte> = Array<Byte>()
            var trb = ""
            try {
                gotRB = drainReadByteFz(ByteBuffer(cur))
            } catch (e: Exception) {
                trb = typeOfFz(e)
            }
            if (refType == "" && got3 != ref) {
                anomalies += 1
            }
            if (refType == "" && gotRB != ref) {
                anomalies += 1
            }
            if (refType != "" && t3 != "" && t3 != refType) {
                anomalies += 1
            }
            for (t in [refType, t3, trb]) {
                if (t != "" && !t.startsWith("IllegalArgumentException") &&
                    !t.startsWith("IOException") && !t.startsWith("IndexOutOfBoundsException")) {
                    anomalies += 1
                }
            }
        }
    }
    for (_ in 0..30) {
        let n = rndModFz(2048)
        let blob = Array<Byte>(n, repeat: 0)
        for (i in 0..n) {
            blob[i] = UInt8(rndModFz(256))
        }
        var ref: Array<Byte> = Array<Byte>()
        var ok = true
        try {
            ref = drainDirectFz(ByteBuffer(blob))
        } catch (e: Exception) {
            ok = false
        }
        if (ok) {
            let g3 = drainBisFz(ByteBuffer(blob), 3)
            if (g3 != ref) {
                anomalies += 1
            }
            let gRB = drainReadByteFz(ByteBuffer(blob))
            if (gRB != ref) {
                anomalies += 1
            }
        }
    }
    anomalies
}

@Test
class TestMutationFuzzInvariants {
    @TestCase
    func mutatedInputsHoldConsumerInvariants(): Unit {
        @Expect(fuzzAllFz(), 0)
    }

    @TestCase
    func seedsHoldConsumerInvariants(): Unit {
        var anomalies = 0
        for (s in seedsFz()) {
            let ref = drainDirectFz(ByteBuffer(s))
            if (drainBisFz(ByteBuffer(s), 3) != ref) {
                anomalies += 1
            }
            if (drainBisFz(ByteBuffer(s), 4096) != ref) {
                anomalies += 1
            }
            if (drainReadByteFz(ByteBuffer(s)) != ref) {
                anomalies += 1
            }
        }
        @Expect(anomalies, 0)
    }
}
