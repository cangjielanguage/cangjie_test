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

func bytesEqCi2(a: Array<Byte>, b: Array<Byte>): Bool {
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

func drainBisCi2(bb: ByteBuffer, cap: Int64): Array<Byte> {
    bb.seek(SeekPosition.Begin(0))
    let bis = BufferedInputStream(bb, cap)
    var acc = ArrayList<Byte>()
    while (true) {
        let b = Array<Byte>(cap, repeat: 0)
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

func drainReadByteCi2(bb: ByteBuffer): Array<Byte> {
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

func drainCopyCi2(bb: ByteBuffer): Array<Byte> {
    bb.seek(SeekPosition.Begin(0))
    let dst = ByteBuffer()
    let _ = copy(bb, to: dst)
    readToEnd(dst)
}

func drainMixedCi2(bb: ByteBuffer): Array<Byte> {
    bb.seek(SeekPosition.Begin(0))
    var acc = ArrayList<Byte>()
    let sizes = [1, 3, 7, 4096]
    var i = 0
    while (true) {
        let sz = sizes[i % 4]
        i += 1
        let b = Array<Byte>(sz, repeat: 0)
        let k = bb.read(b)
        if (k == 0) {
            break
        }
        for (j in 0..k) {
            acc.add(b[j])
        }
    }
    acc.toArray()
}

func invarianceCheck(src: Array<Byte>): Bool {
    let caps = [1, 2, 3, 5, 7, 8, 16, 4096, 65536]
    var allOk = true
    for (cap in caps) {
        if (!bytesEqCi2(drainBisCi2(ByteBuffer(src), cap), src)) {
            allOk = false
        }
    }
    if (!bytesEqCi2(drainReadByteCi2(ByteBuffer(src)), src)) {
        allOk = false
    }
    if (!bytesEqCi2(drainCopyCi2(ByteBuffer(src)), src)) {
        allOk = false
    }
    if (!bytesEqCi2(drainMixedCi2(ByteBuffer(src)), src)) {
        allOk = false
    }
    let bb = ByteBuffer(src)
    bb.seek(SeekPosition.Begin(src.size / 2))
    let rest = readToEnd(bb)
    if (!bytesEqCi2(rest, src.slice(src.size / 2, src.size - src.size / 2))) {
        allOk = false
    }
    allOk
}

func boundaryPayloadCi(): Array<Byte> {
    var acc = ArrayList<Byte>()
    for (i in 0..4095) {
        acc.add(97)
    }
    for (x in [0xE4u8, 0xBDu8, 0xA0u8]) {
        acc.add(x)
    }
    for (x in [0xF0u8, 0x9Fu8, 0x98u8, 0x80u8]) {
        acc.add(x)
    }
    acc.toArray()
}

func mutatedPayloadCi(): Array<Byte> {
    let base = boundaryPayloadCi()
    var acc = ArrayList<Byte>()
    for (i in 0..2000) {
        acc.add(base[i])
    }
    acc.add(0xFFu8)
    for (i in 2000..base.size) {
        acc.add(base[i])
    }
    acc.toArray()
}

func randomBlobCi(seed: Int64, n: Int64): Array<Byte> {
    let blob = Array<Byte>(n, repeat: 0)
    var s = seed
    for (i in 0..n) {
        s = (s * 1103515245 + 12345) & 0x7FFFFFFF
        blob[i] = UInt8(s & 0xFF)
    }
    blob
}

@Test
class TestChunkSizeInvariance {
    @TestCase
    func structuredPayloadsInvariance(): Unit {
        var ok = true
        ok = ok && invarianceCheck(boundaryPayloadCi())
        ok = ok && invarianceCheck("Hello World".toArray())
        ok = ok && invarianceCheck(Array<Byte>())
        ok = ok && invarianceCheck([0x41u8])
        ok = ok && invarianceCheck(Array<Byte>(4097, repeat: 100))
        @Expect(ok, true)
    }

    @TestCase
    func mutatedAndRandomInvariance(): Unit {
        var ok = true
        ok = ok && invarianceCheck(mutatedPayloadCi())
        ok = ok && invarianceCheck(randomBlobCi(8888, 3000))
        ok = ok && invarianceCheck(randomBlobCi(9999, 1))
        @Expect(ok, true)
    }
}
